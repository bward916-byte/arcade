package com.brianward.quartzsitecampfire

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.location.Location
import android.net.Uri
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.automirrored.filled.Undo
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import org.maplibre.android.geometry.LatLng
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter
import java.util.Locale
import kotlin.math.roundToInt

// Gatherings: bonfires, potlucks and meetups campers post for each other. Open to everyone shows where it is. Ask first hides
// the spot until the host says yes. Invite only hides it from everyone but the people the host sends a link to.

// The keys this phone holds: h for a gathering it posted, r for a request it made, i for an invite it opened.
object GatherKeys {
    fun get(kind: String, id: String) = Memory.map("gather.$kind")[id].orEmpty()
    fun set(kind: String, id: String, value: String) = Memory.put("gather.$kind", id, value)
    fun ids(kind: String) = Memory.map("gather.$kind").keys
}

object GatherApi {
    // A made-up gathering for the screen pictures. It never reaches the site.
    private fun sample(id: String) = JSONObject("""{"title":"Saturday bonfire and potluck","when":"Sat 5 PM till late","area":"Dome Rock area, north side","mode":"ask","name":"Sample host","text":"Bring a chair and a dish to share.","going":4,"max":"10","waiting":1,"clat":"33.6480","clon":"-114.3200","cr":"1200","pub":true,"seen":"10"}""").apply {
        if (id == "demo-host") { put("host", true); put("lat", "33.6502"); put("lon", "-114.3170"); put("spot", "White van, orange flag"); put("dir", "Second wash past the kiosk."); put("inviteLeft", 2); put("inviteMax", 3)
            put("asks", JSONArray().put(JSONObject("""{"rid":"a","state":"wait","name":"Sample guest","note":"Two of us and a dog","lat":"33.66","lon":"-114.30"}"""))) }
    }
    suspend fun view(id: String): JSONObject = if (id.startsWith("demo-")) sample(id) else Site.post("/api/gather/$id/view", "k" to GatherKeys.get("h", id), "r" to GatherKeys.get("r", id), "i" to GatherKeys.get("i", id))
    suspend fun host(id: String, action: String, vararg more: Pair<String, Any?>): JSONObject = Site.post("/api/gather/$id/host", *more, "key" to GatherKeys.get("h", id), "action" to action)
    fun words(e: Throwable) = (e as? SiteError)?.message ?: "That did not go through. Check your signal and try again."
}

// A gathering link: qcampfire.com/g/<id>?i=<invite code>, or the kind the site emails, qcampfire.com/?g=<id>&h=<host key>.
// Any keys in it are kept on this phone, so an invited guest is let in and a host manages their gathering here.
fun linkedGather(url: Uri): Sheet.Gather? {
    fun value(name: String, pattern: String) = url.getQueryParameter(name)?.takeIf { Regex(pattern).matches(it) }.orEmpty()
    val parts = url.pathSegments
    val id = if (parts.size == 2 && parts[0] == "g") parts[1] else if (parts.isEmpty()) value("g", "[A-Za-z0-9_-]{4,60}") else ""
    if (!Regex("[A-Za-z0-9_-]{4,60}").matches(id)) return null
    val host = value("h", "[A-Za-z0-9_-]{12,60}")
    for ((kind, key) in listOf("i" to value("i", "[a-z0-9]{8,24}"), "h" to host, "r" to value("r", "[a-z0-9]{12,40}"))) if (key.isNotEmpty()) GatherKeys.set(kind, id, key)
    return Sheet.Gather(id, host.isNotEmpty())
}

class GatherRow(val id: String, o: JSONObject, val mine: String = "") {
    val title = o.str("title"); val whenText = o.str("when"); val area = o.str("area"); val day = o.str("day")
    val mode = o.str("mode"); val miles = if (o.has("mi") && !o.isNull("mi")) o.optDouble("mi") else null; val going = o.optInt("going")
    val detail get() = listOf(whenText, area, miles?.let { if (it < 1) "about a mile away" else "about ${it.roundToInt()} miles away" }.orEmpty(), if (going > 0) "$going coming" else "").filter { it.isNotEmpty() }.joinToString(" · ")
}

private val kinds = listOf(Triple("open", "Open", "Everyone welcome"), Triple("ask", "Ask first", "You approve"), Triple("invite", "Invite", "Your link only"))
private fun kindIcon(mode: String): ImageVector = when (mode) { "open" -> Icons.Filled.Campaign; "invite" -> Icons.Filled.Email; else -> Icons.Filled.PanTool }

@Composable
private fun KindTile(kind: Triple<String, String, String>, on: Boolean?, modifier: Modifier, pick: () -> Unit) =
    Column(modifier.fillMaxHeight().clip(RoundedCornerShape(14.dp)).background(if (on == true) Look.primary else Look.primary.copy(alpha = 0.13f)).clickable(role = Role.Button, onClick = pick).padding(6.dp, 12.dp), Arrangement.spacedBy(5.dp), Alignment.CenterHorizontally) {
        Icon(kindIcon(kind.first), null, Modifier.size(28.dp), tint = if (on == true) Color.White else Look.primary)
        Text(kind.second, color = if (on == true) Color.White else Look.ink, fontSize = 15.sp, fontWeight = FontWeight.Bold)
        Text(kind.third, color = if (on == true) Color.White else Look.quiet, fontSize = 12.sp, lineHeight = 15.sp, textAlign = TextAlign.Center)
    }

private object GatherBox { var rows by mutableStateOf(emptyList<GatherRow>()); var yours by mutableStateOf(emptyList<GatherRow>()); var at: Pair<Double, Double>? = null; var note by mutableStateOf("") }

@Composable
fun GatherList() {
    val scope = rememberCoroutineScope()
    var busy by remember { mutableStateOf(false) }

    // The phone's own gatherings, read with the keys it holds, so a host or guest can always get back to them.
    suspend fun yours() {
        if (Account.signedIn) Site.mine()?.gather?.forEach { (id, key) -> if (GatherKeys.get("h", id).isEmpty()) GatherKeys.set("h", id, key) }
        val found = LinkedHashMap<String, GatherRow>()
        for (kind in listOf("h", "r")) for (id in GatherKeys.ids(kind)) {
            if (id in found) continue
            val v = runCatching { GatherApi.view(id) }.getOrNull() ?: continue
            if (v.optBoolean("past")) continue
            val waiting = v.optInt("waiting")
            val words = if (kind == "h") (if (v.optBoolean("pending")) "Yours: check your email to put it up" else if (waiting > 0) "You are hosting · $waiting waiting for your answer" else "You are hosting")
                else when (v.str("state")) { "yes" -> "You are going"; "wait" -> "You asked: waiting for the host"; "no" -> "The host said no this time"; else -> "" }
            if (words.isNotEmpty()) found[id] = GatherRow(id, v, words)
        }
        GatherBox.yours = found.values.sortedBy { it.day }
    }
    suspend fun load(asked: Boolean = false) {
        yours()
        val at = GatherBox.at
        runCatching {
            val raw = Site.fetch("/api/gather/near", (if (at == null) JSONObject() else JSONObject().put("lat", at.first.toString()).put("lon", at.second.toString())).toString())
            JSONArray(raw).objects().map { GatherRow(it.str("id"), it) }
        }.onSuccess {
            GatherBox.rows = it
            val own = GatherBox.yours.map { y -> y.id }.toSet(); val n = it.count { r -> r.id !in own }
            GatherBox.note = if (at == null) "" else if (n == 0) "No gatherings near you right now. Be the first: host one below." else if (n == 1) "Found 1 gathering near you." else "Found $n gatherings near you."
        }.onFailure { GatherBox.note = GatherApi.words(it) }
    }
    val near = rememberLocator { at ->
        if (at == null) { busy = false; GatherBox.note = noLocation } else { GatherBox.at = at.latitude to at.longitude; scope.launch { load(true); busy = false } }
    }
    LaunchedEffect(App.sheet == null, Account.key) { if (App.sheet == null) load() }
    val own = GatherBox.yours.map { it.id }.toSet()
    val shown = GatherBox.rows.filter { it.id !in own }.sortedBy { it.day }

    Pull({ load() }) {
        LazyColumn(Modifier.fillMaxSize(), rememberSaveableList("gather"), PaddingValues(16.dp, 2.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            item { DesertBanner("Gatherings", "Bonfires, potlucks and meetups by campers") }
            item { WideButton(if (busy) "Finding where you are…" else "Find gatherings near me", Icons.Filled.MyLocation, enabled = !busy) { busy = true; near() } }
            if (GatherBox.note.isNotEmpty()) item { Small(GatherBox.note) }
            if (GatherBox.yours.isNotEmpty()) { item { Heading("Yours") }; items(GatherBox.yours, key = { "y" + it.id }) { GatherLine(it) } }
            if (shown.isNotEmpty()) { item { Heading(if (GatherBox.at != null) "Coming up near you" else "Coming up") }; items(shown, key = { it.id }) { GatherLine(it) } }
            item {
                Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) {
                    Heading("Host a gathering")
                    Small("Pick who can come. You can change it on the next screen.")
                    Row(Modifier.height(IntrinsicSize.Min), Arrangement.spacedBy(8.dp)) { for (k in kinds) KindTile(k, null, Modifier.weight(1f)) { App.sheet = Sheet.Host(k.first) } }
                }
            }
            item { Small("Campers arrange these themselves. Campfire does not run or check them. Always tell someone where you are going and when to expect you back.") }
        }
    }
}

@Composable
private fun GatherLine(row: GatherRow) = Row(Modifier.fillMaxWidth().card(14.dp).clickable(role = Role.Button) { App.sheet = Sheet.Gather(row.id) }.padding(12.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
    val tint = if (row.mode == "open") Look.primary else Look.accent
    Box(Modifier.size(38.dp).clip(CircleShape).background(tint), Alignment.Center) { Icon(kindIcon(row.mode), null, Modifier.size(20.dp), tint = Color.White) }
    Column(Modifier.weight(1f)) {
        Text(row.title, fontSize = 16.sp, fontWeight = FontWeight.SemiBold)
        Small(row.detail)
        Small(row.mine.ifEmpty { if (row.mode == "open") "Open to everyone" else "Ask first" }, color = tint, weight = FontWeight.Bold)
    }
    Icon(Icons.Filled.ChevronRight, null, tint = Look.quiet)
}

@Composable
private fun Fact(icon: ImageVector, name: String, value: String) = Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
    Icon(icon, null, Modifier.size(22.dp), tint = Look.primary)
    Column { Small(name); SelectionContainer { Body(value, weight = FontWeight.SemiBold) } }
}
@Composable
private fun Part(title: String, foot: String = "", content: @Composable ColumnScope.() -> Unit) = Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
    Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) { if (title.isNotEmpty()) Heading(title); content() }
    if (foot.isNotEmpty()) Small(foot)
}

// One gathering, as a guest or as its host.
@Composable
fun GatherScreen(id: String, confirm: Boolean, close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val focus = LocalFocusManager.current
    var g by remember { mutableStateOf<JSONObject?>(null) }
    var gone by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var good by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var name by remember { mutableStateOf(Memory["gather.name"]) }
    var words by remember { mutableStateOf("") }
    var mail by remember { mutableStateOf("") }
    var spot by remember { mutableStateOf("") }
    var directions by remember { mutableStateOf("") }
    val replies = remember { mutableStateMapOf<String, String>() }
    var asking by remember { mutableStateOf("") }      // a question before something that cannot be undone
    var reported by remember { mutableStateOf(false) }
    fun s(key: String) = g?.str(key).orEmpty()
    fun b(key: String) = g?.optBoolean(key) == true
    fun n(key: String) = g?.optInt(key) ?: 0

    fun take(fresh: JSONObject) {
        val first = g == null
        g = fresh
        if (b("host")) {
            if (s("key").isNotEmpty()) GatherKeys.set("h", id, s("key"))
            if (first) { spot = s("spot"); directions = s("dir") }
        }
    }
    // A gathering that has been removed replaces the whole page with that news.
    fun fail(e: Throwable) { good = false; if ((e as? SiteError)?.code == 404) { gone = true; GatherKeys.set("h", id, ""); GatherKeys.set("r", id, "") } else note = GatherApi.words(e) }
    suspend fun reload() { runCatching { GatherApi.view(id) }.onSuccess { take(it) }.onFailure { fail(it) } }
    fun act(action: String, vararg more: Pair<String, Any?>, done: String = "") = scope.launch { focus.clearFocus(); runCatching { GatherApi.host(id, action, *more) }.onSuccess { take(it); note = done; good = true }.onFailure { fail(it) } }

    LaunchedEffect(id) {
        reload()
        if (confirm && b("host") && b("pending")) act("confirm", done = "Email confirmed. Your gathering is up.")      // the host opened the link from their email
        // A host waiting on requests, or a guest waiting on an answer, sees changes without pulling down.
        while (!gone) { delay(20_000); if (b("host") || s("state") == "wait") runCatching { GatherApi.view(id) }.onSuccess { take(it) }.onFailure { if ((it as? SiteError)?.code == 404) fail(it) } }
    }
    val sure = b("open") || b("invited") && n("inviteLeft") > 0          // open gatherings and unused invite links let a guest straight in
    fun send(at: Location?) = scope.launch {
        busy = true; note = ""; good = false
        val fields = arrayListOf<Pair<String, Any?>>("name" to name.trim(), "note" to words.trim(), "i" to GatherKeys.get("i", id))
        if (at != null) fields += listOf("glat" to at.latitude.toString(), "glon" to at.longitude.toString(), "email" to mail.trim().ifEmpty { if (Account.signedIn) Account.email else "" })
        runCatching { Site.post("/api/gather/$id/ask", *fields.toTypedArray()) }.onSuccess { Memory["gather.name"] = name.trim(); GatherKeys.set("r", id, it.str("r")); reload() }.onFailure { fail(it) }
        busy = false
    }
    val here = rememberLocator { at -> if (at == null) { busy = false; note = "The host asks to see where you are before sharing the spot. $noLocation" } else send(at) }
    fun leave() = scope.launch { runCatching { Site.post("/api/gather/$id/leave", "r" to GatherKeys.get("r", id)) }.onSuccess { GatherKeys.set("r", id, ""); reload() }.onFailure { fail(it) } }

    val link = Site.BASE + "/g/" + id
    val invite = link + "?i=" + s("invite")
    fun facebook(to: String) = context.openWeb("https://www.facebook.com/sharer/sharer.php?u=" + Uri.encode(to))

    OverScreen("Gathering", close) {
        if (gone) { Body("This gathering is no longer here. The host may have removed it."); return@OverScreen }
        if (g == null) { Waiting(note.isNotEmpty(), note); return@OverScreen }
        if (b("host") && b("pending")) Part("Not up yet") {
            Body("We emailed you a link. Open it to put your gathering up. Until then only you can see it.")
            WideButton("Check again", Icons.Filled.Refresh) { scope.launch { reload() } }
        }
        Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Look.primary).padding(16.dp), Arrangement.spacedBy(6.dp)) {
            Icon(kindIcon(s("mode")), null, Modifier.size(30.dp), tint = Color.White)
            Text(s("title"), color = Color.White, fontSize = 22.sp, lineHeight = 27.sp, fontWeight = FontWeight.ExtraBold)
            Text(when (s("mode")) { "open" -> "Open to everyone. No need to ask."; "invite" -> "By invitation. The host's link shows the exact spot."; else -> "Ask first. The host approves who gets the exact spot." }, color = Color.White, fontSize = 14.sp)
        }
        Part("") {
            Fact(Icons.Filled.Schedule, "When", s("when"))
            Fact(Icons.Filled.Person, "Host", s("name"))
            if (n("going") > 0 || s("max").isNotEmpty()) Fact(Icons.Filled.Groups, "Coming", "${n("going")}" + if (s("max").isEmpty()) "" else " of " + s("max"))
            if (b("full") && !b("host") && s("state") != "yes") Body("This gathering is full", color = alarm, weight = FontWeight.Bold)
            if (s("photo").isNotEmpty()) AsyncImage(Site.photo(s("photo")), "Photo from the host", Modifier.fillMaxWidth().height(200.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Crop)
        }
        // Where: the exact spot for those let in, a circle for everyone else, or the host's own words.
        val lat = s("lat").toDoubleOrNull(); val lon = s("lon").toDoubleOrNull(); val cLat = s("clat").toDoubleOrNull(); val cLon = s("clon").toDoubleOrNull()
        if (lat != null && lon != null) Part("Exact spot", if (!b("host") && !b("open")) "Please keep the spot to yourself." else "") {
            Fact(Icons.Filled.Place, "Coordinates", s("lat") + ", " + s("lon"))
            if (s("spot").isNotEmpty()) Fact(Icons.Filled.Visibility, "How to spot the camp", s("spot"))
            if (s("dir").isNotEmpty()) Fact(Icons.Filled.Signpost, "Directions from the host", s("dir"))
            SpotMap(lat, lon, 0.0)
            WideButton("Open in Maps", Icons.Filled.Directions) { context.directions("$lat,$lon") }
        } else if (cLat != null && cLon != null && !b("past")) Part(s("area"), "The camp is at a random place inside this circle, never at its middle.") { SpotMap(cLat, cLon, s("cr").toDoubleOrNull() ?: 1200.0) }
        else Part("Where") {
            Body(s("area"))
            if (b("past")) Small("This gathering has ended.")
            if (s("spot").isNotEmpty()) Body(s("spot"))
            if (s("dir").isNotEmpty()) Fact(Icons.Filled.Signpost, "Directions from the host", s("dir"))
            else if (!b("past") && !b("open") && s("spot").isEmpty() && !b("host")) Small(if (s("mode") == "invite") "By invitation: the host's invite link shows how to get there." else "The host shares directions with people they approve.")
        }
        if (s("text").isNotEmpty()) Part("Details") { Body(s("text")) }

        if (b("host")) {
            if (s("mode") != "invite" && !b("pending")) Part("Tell people about it", if (s("mode") == "open") "This link shows the place and time, the same as this page does." else "This link shows only the general area. People ask you first, and you choose who gets the exact spot.") {
                WideButton("Share on Facebook", Icons.Filled.Groups) { facebook(link) }
                WideButton("Copy a ready-made post", Icons.Filled.ContentCopy, strong = false) {
                    val post = s("title") + "\n" + s("when") + " · " + s("area") + "\n" + (if (s("mode") == "open") "Everyone is welcome. Details here:" else "Ask to come here, and I will send you the exact spot:") + "\n" + link
                    (context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager).setPrimaryClip(ClipData.newPlainText("Gathering", post)); note = "Post copied. Paste it into a Facebook group, Nextdoor or a text."; good = true
                }
                WideButton("Share another way", Icons.Filled.Share, strong = false) { context.share(s("title") + ", " + s("when") + " " + link) }
            }
            if (s("mode") != "open") {
                val most = maxOf(3, n("inviteMax"))
                Part("Invite people", "Your invite link lets $most people in without asking. It has ${n("inviteLeft")} of $most places left. Anyone who gets the link can take a place and see where you camp, so on Facebook send it in a message or to a group you trust." + if (b("pending")) " It starts working once you open the link we emailed you." else "") {
                    WideButton("Text an invite", Icons.Filled.Sms) {
                        val said = "You are invited: " + s("title") + ", " + s("when") + ". Tap to say you are coming and see the spot: " + invite
                        runCatching { context.startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:")).putExtra("sms_body", said).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }.onFailure { context.share(said) }
                    }
                    WideButton("Invite on Facebook", Icons.Filled.Groups, strong = false) { facebook(invite) }
                    WideButton("Send it another way", Icons.Filled.Share, strong = false) { context.share(s("title") + ", " + s("when") + " " + invite) }
                    WideButton("Make a new invite link", Icons.Filled.Refresh, strong = false) { act("newinvite", done = "New link made. The old one no longer works.") }
                }
                Part("Directions for people you let in", "Only approved and invited guests see these, with the exact spot.") {
                    TypeBox("How to spot the camp", spot, { spot = it })
                    TypeBox("Directions", directions, { directions = it }, lines = 3)
                    WideButton("Save directions", Icons.Filled.Check) { act("edit", "spot" to spot, "dir" to directions, done = "Directions saved.") }
                }
            }
            // With no spot on the map a gathering is never in the nearby list, so there is nothing to choose.
            if (s("mode") == "ask" && s("lat").isNotEmpty()) Part("Who can find it", "Either way, guests see only a circle until you approve them.") {
                val now = if (b("pub")) s("seen").ifEmpty { "3" } else ""
                SeenChips(now) { pick -> act("public", "pub" to pick.isNotEmpty(), "seen" to pick.ifEmpty { "3" }, done = "Saved.") }
            }
            Part("${n("waiting")} waiting · ${n("going")} coming") {
                val asks = g?.objects("asks").orEmpty()
                if (asks.isEmpty()) Body("Nobody has asked yet.", color = Look.quiet)
                for (one in asks) Column(verticalArrangement = Arrangement.spacedBy(7.dp)) {
                    val rid = one.str("rid"); val state = one.str("state")
                    Row { Body(one.str("name"), Modifier.weight(1f), weight = FontWeight.SemiBold); Small(if (state == "yes") "Coming" else if (state == "no") "Declined" else "Waiting", weight = FontWeight.Bold) }
                    if (one.str("note").isNotEmpty()) Body(one.str("note"))
                    val a = one.str("lat").toDoubleOrNull(); val o = one.str("lon").toDoubleOrNull()
                    if (a != null && o != null && lat != null && lon != null) Small("Was about ${two(gap(a, o, lat, lon) / 1609.34, 1)} miles from your camp when asking.")
                    if (one.str("via") == "invite") Small("Came by your invite link.")
                    val reply = replies[rid] ?: one.str("reply")
                    TypeBox("Message to send with your answer (optional)", reply, { replies[rid] = it })
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        if (state != "yes") WideButton("Approve", Icons.Filled.Check, Modifier.weight(1f)) { act("approve", "rid" to rid, "reply" to reply.trim()) }
                        if (state != "no") WideButton(if (state == "yes") "Remove" else "Decline", Icons.Filled.Close, Modifier.weight(1f), strong = false, tint = alarm) { act("decline", "rid" to rid, "reply" to reply.trim()) }
                    }
                }
            }
            WideButton("Remove this gathering", Icons.Filled.Delete, strong = false, tint = alarm) { asking = "remove" }
        } else if (!b("past")) {
            val state = s("state"); val reply = s("reply")
            when {
                state == "yes" -> Part("You are in", "Going to a camp you do not know? Always tell someone where you are going and when to expect you back, and leave if it does not feel right. Campfire does not check hosts or guests.") {
                    if (reply.isNotEmpty()) Body(s("name") + " says: " + reply)
                    Body("The host knows you are coming.")
                    WideButton("I can no longer come", Icons.Filled.Close, strong = false, tint = alarm) { asking = "leave" }
                }
                state == "wait" -> Part("Asked. Waiting for the host") { Body("The spot shows here once the host says yes."); WideButton("Take my request back", Icons.AutoMirrored.Filled.Undo, strong = false, tint = alarm) { leave() } }
                state == "no" -> Part("The host could not fit you in this time") { if (reply.isNotEmpty()) Body(s("name") + " says: " + reply) }
                s("mode") == "invite" && !b("invited") -> Part("By invitation") { Body("Ask the host for their invite link.") }
                b("full") -> {}
                else -> Part(if (sure) "Want to come?" else "Ask to come", if (sure) "" else "Asking shares where you are right now with the host, and only the host, so they can see who is asking.") {
                    Body(if (sure) "Tell ${s("name")} you are coming." else "${s("name")} answers, then you see the exact spot.")
                    TypeBox("Your first name", name, { name = it }, wrong = note.startsWith("Add your"))
                    TypeBox("A note for the host (optional)", words, { words = it })
                    if (!sure) TypeBox(if (Account.signedIn) "Email for the answer (leave empty to use ${Account.email})" else "Email me the answer (optional)", mail, { mail = it }, keys = KeyboardType.Email)
                    WideButton(if (busy) "Sending…" else if (sure) "I am coming" else "Ask to come", if (sure) Icons.Filled.Check else Icons.AutoMirrored.Filled.Send, enabled = !busy) {
                        focus.clearFocus(); good = false
                        if (name.isBlank()) note = "Add your first name." else if (sure) send(null) else { busy = true; here() }
                    }
                    if (note.isNotEmpty()) Small(note, color = if (good) Look.primary else alarm, weight = FontWeight.SemiBold)
                }
            }
        }
        if (note.isNotEmpty() && (b("host") || s("state").isNotEmpty())) Body(note, color = if (good) Look.primary else alarm, weight = FontWeight.SemiBold)
        if (!b("host")) {
            WideButton(if (reported) "Reported. Thank you." else "Report this gathering", Icons.Filled.Flag, strong = false, tint = alarm, enabled = !reported) { asking = "report" }
            Small("Report anything unsafe, abusive or not a real gathering. Reported gatherings are reviewed and removed within 24 hours.")
        }
    }
    when (asking) {
        "remove" -> Sure("Remove this gathering? Guests lose the page and the spot.", "Remove it", close = { asking = "" }) { scope.launch { runCatching { GatherApi.host(id, "delete") }.onSuccess { GatherKeys.set("h", id, ""); close() }.onFailure { fail(it) } } }
        "leave" -> Sure("Give up your place at this gathering?", "I can no longer come", "Keep my place", { asking = "" }) { leave() }
        "report" -> Sure("Report this gathering as unsafe, abusive or not real?", "Report it", "Cancel", { asking = "" }) { reported = true; scope.launch { runCatching { Site.post("/api/gather/$id/report") } } }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun Chips(options: List<Pair<String, String>>, value: String, pick: (String) -> Unit) = FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) { for ((id, name) in options) Chip(name, id == value) { pick(id) } }

@Composable
private fun SeenChips(value: String, pick: (String) -> Unit) = Chips(listOf("25", "10", "5", "3", "1").map { it to if (it == "1") "Within 1 mile" else "Within $it miles" } + ("" to "Only with my link"), value, pick)

// Hosting a gathering: one short page for each question, so nothing needs scrolling.
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HostScreen(start: String, close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val focus = LocalFocusManager.current
    var step by remember { mutableIntStateOf(if (App.demo == "host.map") 3 else 0) }
    var bad by remember { mutableStateOf("") }            // the box that needs fixing
    var note by remember { mutableStateOf("") }
    var leaving by remember { mutableStateOf(false) }
    var title by remember { mutableStateOf("") }
    var whenText by remember { mutableStateOf("") }
    var day by remember { mutableStateOf(LocalDate.now().plusDays(1)) }
    var picking by remember { mutableStateOf(false) }
    var mode by remember { mutableStateOf(start) }
    var seen by remember { mutableStateOf("25") }
    var room by remember { mutableStateOf("") }
    var places by remember { mutableStateOf("3") }
    var area by remember { mutableStateOf("") }
    var onMap by remember { mutableStateOf(start != "open") }
    var pin by remember { mutableStateOf(LatLng(Town.LAT, Town.LON)) }
    var jump by remember { mutableIntStateOf(0) }
    var placed by remember { mutableStateOf(false) }
    var spot by remember { mutableStateOf("") }
    var directions by remember { mutableStateOf("") }
    var name by remember { mutableStateOf(Memory["gather.name"]) }
    var text by remember { mutableStateOf("") }
    var photo by remember { mutableStateOf<ByteArray?>(null) }
    var busy by remember { mutableStateOf(false) }
    val pages = listOf("what", "who", "where") + (if (onMap) listOf("map") else emptyList()) + (if (mode != "open") listOf("find") else emptyList()) + listOf("you", "extras", "post")
    val page = pages[step.coerceAtMost(pages.lastIndex)]
    val heading = mapOf("what" to "What and when", "who" to "Who can come", "where" to "Where", "map" to "Mark the spot", "find" to "Finding your camp", "you" to "About you", "extras" to "Details and photo", "post" to "Ready to post")[page]!!
    val locate = rememberLocator { at -> if (at == null) note = "Your phone did not share its location. Slide the map to the spot." else { pin = LatLng(at.latitude, at.longitude); jump++ } }
    val choose = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri -> if (uri != null) scope.launch { photo = withContext(Dispatchers.IO) { shrink(context, uri, 1600, 80) }; note = if (photo == null) "That photo could not be read. Try another one." else "" } }

    fun post() = scope.launch {
        busy = true
        runCatching {
            val open = mode == "open"
            val pictured = photo?.let { Site.upload(it) }
            val fields = arrayListOf<Pair<String, Any?>>("mode" to mode, "title" to title.trim(), "when" to whenText.trim(), "day" to day.toString(), "area" to area.trim(), "lat" to if (onMap) two(pin.latitude, 5) else "", "lon" to if (onMap) two(pin.longitude, 5) else "",
                "spot" to if (open) "" else spot.trim(), "dir" to if (open) "" else directions.trim(), "text" to text.trim(), "name" to name.trim(), "email" to Account.email, "open" to open, "cr" to "1200",
                "pub" to (open || mode == "ask" && seen.isNotEmpty() && onMap), "seen" to seen.ifEmpty { "25" }, "max" to if (mode == "ask") room else "", "invMax" to if (mode == "invite") places else "3")
            if (pictured != null) fields += "photo" to pictured
            Site.post("/api/gather", *fields.toTypedArray())
        }.onSuccess { back ->
            Memory["gather.name"] = name.trim()
            val id = back.str("id")
            if (id.isEmpty()) note = "That did not go through. Try again." else { GatherKeys.set("h", id, back.str("key")); close(); App.sheet = Sheet.Gather(id) }
        }.onFailure { note = GatherApi.words(it) }
        busy = false
    }
    val terms = rememberTerms()
    // Next, or Post on the last page. Each page checks its own boxes, and the box that needs fixing turns red.
    fun forward() {
        focus.clearFocus(); note = ""; bad = ""
        fun stop(key: String, words: String) { bad = key; note = words }
        when (page) {
            "what" -> if (title.trim().length < 3) return stop("title", "Say what it is, in a few words.") else if (whenText.trim().length < 2) return stop("when", "Say when: a day and a time.")
            "where" -> if (area.trim().length < 2) return stop("area", if (mode == "open") "Say where it is, the way you would on a notice board." else "Name the general area, like Dome Rock, north side.")
            "find" -> if (!onMap && directions.trim().length < 5 && spot.trim().length < 5) return stop("directions", "With no pin on the map, add directions so the people you let in can find you.")
            "you" -> if (name.isBlank()) return stop("name", "Add the host name. It is shown on the gathering.") else if (!Account.signedIn) return stop("email", "Sign in with your email first: enter it, then the code we send.")
            "post" -> return terms { post() }
        }
        step++
    }
    fun back() { note = ""; bad = ""; if (step > 0) step-- else if (title.isEmpty() && whenText.isEmpty() && area.isEmpty()) close() else leaving = true }
    BackHandler { back() }

    Column(Modifier.fillMaxSize().background(Look.page).clickable(enabled = false) {}.safeDrawingPadding()) {
        Row(Modifier.fillMaxWidth().padding(16.dp, 6.dp, 10.dp, 6.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
            if (step > 0) RoundButton(Icons.AutoMirrored.Filled.ArrowBack, "Back") { back() }
            Text(heading, Modifier.weight(1f), fontSize = 21.sp, fontWeight = FontWeight.ExtraBold)
            Small("${step + 1} of ${pages.size}")
            RoundButton(Icons.Filled.Close, "Cancel") { if (title.isEmpty() && whenText.isEmpty() && area.isEmpty()) close() else leaving = true }
        }
        Row(Modifier.padding(horizontal = 16.dp), Arrangement.spacedBy(4.dp)) { for (i in pages.indices) Box(Modifier.weight(1f).height(6.dp).clip(CircleShape).background(if (i <= step) Look.primary else Color(0x33000000))) }
        @Composable fun Entry(label: String, key: String, value: String, hint: String, lines: Int = 1, change: (String) -> Unit) = Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            TypeBox(label, value, { change(it); if (bad == key) { bad = ""; note = "" } }, wrong = bad == key, lines = lines)
            if (bad == key) Small(note, color = alarm, weight = FontWeight.SemiBold) else Small(hint)
        }
        if (page == "map") Column(Modifier.weight(1f).padding(16.dp, 10.dp), Arrangement.spacedBy(8.dp)) {
            Small(if (mode == "open") "Slide the map until the pin sits on the place. Everyone sees this pin." else "Slide the map until the pin sits on your camp. Others see only a circle this size, never the pin.")
            LaunchedEffect(Unit) { if (!placed) { placed = true; if (context.mayLocate()) locate() } }
            Box(Modifier.weight(1f)) {
                PinMap(pin, jump, mode != "open", Modifier.fillMaxSize().clip(RoundedCornerShape(12.dp))) { pin = it }
                RoundButton(Icons.Filled.MyLocation, "Center on where I am now", Modifier.align(Alignment.BottomEnd).padding(10.dp), back = Look.card) { note = ""; locate() }
            }
            Small("The pin is at ${two(pin.latitude, 5)}, ${two(pin.longitude, 5)}")
        } else key(page) { Column(Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(16.dp, 12.dp), Arrangement.spacedBy(14.dp)) {
            when (page) {
                "what" -> {
                    Entry("What is it", "title", title, "Like: Saturday bonfire and potluck") { title = it }
                    Entry("When", "when", whenText, "In your own words, like: Sat 5 PM till late") { whenText = it }
                    Small("Day it happens", weight = FontWeight.SemiBold)
                    WideButton(day.format(DateTimeFormatter.ofPattern("EEEE, MMMM d", Locale.US)), Icons.Filled.CalendarMonth, strong = false) { focus.clearFocus(); picking = true }
                }
                "who" -> {
                    Row(Modifier.height(IntrinsicSize.Min), Arrangement.spacedBy(8.dp)) { for (k in kinds) KindTile(k, mode == k.first, Modifier.weight(1f)) { mode = k.first; onMap = k.first != "open" } }
                    Small(when (mode) { "open" -> "Open: the place shows to everyone, like a notice. Best at a public landmark, not your own camp."; "ask" -> "Ask first: the camp spot stays hidden. People ask, and you choose who gets it."; else -> "Invite: it is on no list. Only the people you send your link to can come." })
                    if (mode == "ask") {
                        Small("Room for", weight = FontWeight.SemiBold); Chips(listOf("" to "No limit", "5" to "5 guests", "10" to "10", "20" to "20", "50" to "50"), room) { room = it }
                        Small("Who can find it", weight = FontWeight.SemiBold); SeenChips(seen) { seen = it }
                    }
                    if (mode == "invite") { Small("Your link lets in", weight = FontWeight.SemiBold); Chips(listOf("3", "5", "10", "20").map { it to "$it people" }, places) { places = it } }
                }
                "where" -> {
                    Entry(if (mode == "open") "Where is it" else "General area", "area", area, if (mode == "open") "Like: La Posa South, by the entrance kiosk. Everyone can see this." else "Like: Dome Rock area, north side. Everyone sees this, and nothing more exact.") { area = it }
                    Row(Modifier.fillMaxWidth().card(12.dp).clickable(role = Role.Switch) { onMap = !onMap }.padding(14.dp, 8.dp), verticalAlignment = Alignment.CenterVertically) { Body("Mark the spot on a map", Modifier.weight(1f), weight = FontWeight.SemiBold); Switch(onMap, { onMap = it }) }
                    Small(if (onMap) (if (mode == "open") "Next you place a pin that everyone sees." else "Next you place a pin. Only people you let in see it.") else if (mode == "open") "No pin: people go by the words above." else "No pin: next you add directions. Campers nearby will not find it in the list; only your link works.")
                }
                "find" -> {
                    Entry("How to spot the camp", "spot", spot, "Like: white van, orange flag") { spot = it }
                    Entry("Directions to the camp", "directions", directions, "Only people you approve or invite see these.", 3) { directions = it }
                }
                "you" -> {
                    Entry("Host name", "name", name, "Shown on the gathering. A first name is enough.") { name = it }
                    AccountBox("You get a note each time someone asks to come.", bad == "email" && !Account.signedIn)
                    if (bad == "email" && !Account.signedIn) Small(note, color = alarm, weight = FontWeight.SemiBold)
                }
                "extras" -> {
                    Entry("Details (optional)", "text", text, "Like: bring a chair and a dish to share", 3) { text = it }
                    if (photo != null) AsyncImage(photo, "Your photo", Modifier.fillMaxWidth().height(170.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Crop)
                    WideButton(if (photo == null) "Add a photo (optional)" else "Choose a different photo", Icons.Filled.PhotoLibrary, strong = false) { choose.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
                    if (photo != null) WideButton("Remove the photo", Icons.Filled.Delete, strong = false, tint = alarm) { photo = null }
                    Small("A photo of the spot or a past gathering helps people say yes. It shows after a quick check.")
                }
                else -> {
                    Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(4.dp)) {
                        Text(title, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                        Body(listOf(whenText, area).filter { it.isNotBlank() }.joinToString(" · "))
                        Small(when (mode) { "open" -> "Open to everyone" + if (onMap) " · pin shown to all" else ""; "invite" -> "Invite only · your link lets in $places people"
                            else -> "Ask first" + (if (room.isEmpty()) "" else " · room for $room") + if (seen.isEmpty() || !onMap) " · found by your link only" else " · campers within $seen ${if (seen == "1") "mile" else "miles"} can find it" }, color = Look.primary, weight = FontWeight.SemiBold)
                    }
                    Small("Staying safe: you are inviting people you may not know. Approve only people you are comfortable with, have a friend there, and decline anyone you are unsure about. On BLM land, large organized group events need a permit and campfire rules change with conditions.")
                    TermsLine("posting")
                }
            }
        } }
        Column(Modifier.padding(16.dp, 8.dp), Arrangement.spacedBy(6.dp)) {
            if (note.isNotEmpty() && bad.isEmpty()) Small(note, color = alarm, weight = FontWeight.SemiBold)
            WideButton(if (busy) "Posting…" else if (page == "post") "Post the gathering" else "Next", enabled = !busy) { forward() }
        }
    }
    if (picking) {
        val today = LocalDate.now().atStartOfDay().toInstant(ZoneOffset.UTC).toEpochMilli()
        val state = rememberDatePickerState(day.atStartOfDay().toInstant(ZoneOffset.UTC).toEpochMilli(), selectableDates = object : SelectableDates { override fun isSelectableDate(utcTimeMillis: Long) = utcTimeMillis >= today })
        DatePickerDialog({ picking = false }, colors = pickerColors(), confirmButton = { WideButton("Use this day", modifier = Modifier.padding(8.dp)) { state.selectedDateMillis?.let { day = Instant.ofEpochMilli(it).atZone(ZoneOffset.UTC).toLocalDate() }; picking = false } }) { DatePicker(state, colors = pickerColors()) }
    }
    if (leaving) Sure("Stop and throw away this gathering?", "Throw it away", "Keep going", { leaving = false }) { close() }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun pickerColors() = DatePickerDefaults.colors(containerColor = Look.card, titleContentColor = Look.quiet, headlineContentColor = Look.ink, weekdayContentColor = Look.quiet, dayContentColor = Look.ink,
    selectedDayContainerColor = Look.primary, selectedDayContentColor = Color.White, todayContentColor = Look.primary, todayDateBorderColor = Look.primary,
    selectedYearContainerColor = Look.primary, selectedYearContentColor = Color.White, currentYearContentColor = Look.primary, navigationContentColor = Look.ink)

// ---- the terms ----

// Shown above every Post button: posting means agreeing to the terms.
@Composable
fun TermsLine(verb: String) {
    val context = LocalContext.current
    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Small("By $verb you agree to the terms of use: be kind, nothing objectionable. Posts are checked, and anyone can report one.")
        WideButton("Read the terms", Icons.Filled.Description, strong = false) { context.openWeb(Site.BASE + "/terms") }
    }
}

// The first time someone posts anything, they are asked to agree to the terms. The answer is remembered on the phone.
@Composable
fun rememberTerms(): (() -> Unit) -> Unit {
    var held by remember { mutableStateOf<(() -> Unit)?>(null) }
    held?.let { go ->
        AlertDialog({ held = null }, confirmButton = { WideButton("I agree", modifier = Modifier) { Memory.turn("agreedTerms", true); held = null; go() } }, dismissButton = { WideButton("Cancel", modifier = Modifier, strong = false) { held = null } },
            title = { Text("Before you post") }, text = { Text("Posting means you agree to the terms of use. Be kind. No nudity, hate, threats, scams or anything illegal. Posts are checked, anyone can report one, and people who break the rules are blocked.") }, containerColor = Look.card)
    }
    return { go -> if (Memory.on("agreedTerms")) go() else held = go }
}
