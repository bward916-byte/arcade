package com.brianward.quartzsitecampfire

import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.automirrored.filled.Undo
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject

// Camp Helpers: services that campers and locals post on the site (deliveries, repairs, rides, pet care).
private val serviceKinds = listOf("delivery" to "Delivery", "repairs" to "Repairs", "rides" to "Rides", "pets" to "Pet care", "other" to "Other")
private fun kindName(id: String) = (serviceKinds + ("cleaning" to "Cleaning")).firstOrNull { it.first == id }?.second ?: "Service"

class Helper(val id: String, d: JSONObject) {
    val title = d.str("title"); val price = d.str("price"); val text = d.str("text"); val kind = d.str("kind"); val ts = d.optLong("ts")
    val phone = d.str("phone").filter { it.isDigit() || it == '+' }
}

// One of the signed-in person's own ads or services, with the private token that lets it be changed.
class MyAd(val id: String, val token: String, val data: JSONObject) {
    val title get() = data.str("title")
    val service get() = data.str("cat") == "services"
    val state: String get() {
        if (data.optBoolean("pending")) return "Not up yet"
        if (data.optBoolean("sold")) return if (service) "Paused" else "Marked sold"
        if (data.str("flag").isNotEmpty()) return "Hidden while it is checked"
        val today = DayBook.today().toString()       // the site counts days in Arizona time
        if (data.str("run") == "dates") { if (data.str("from") > today) return "Starts " + data.str("from"); if (data.str("to").isNotEmpty() && data.str("to") < today) return "Ended " + data.str("to") }
        return "Showing"
    }
}
class Posted(val ads: List<MyAd>, val gather: List<Pair<String, String>>, val questions: Map<String, String>)

// Everything posted with the signed-in email: ads and services, gatherings hosted, and the keys to questions.
suspend fun Site.mine(): Posted? = runCatching {
    val o = JSONObject(fetch("/api/account/mine"))
    Posted(o.objects("ads").mapNotNull { r -> r.optJSONObject("data")?.let { MyAd(r.str("id"), r.str("token"), it) } }, o.objects("gather").map { it.str("id") to it.str("key") }.filter { it.second.isNotEmpty() },
        o.optJSONObject("questions")?.let { q -> q.keys().asSequence().associateWith { q.str(it) } }.orEmpty())
}.getOrNull()

private suspend fun manage(ad: MyAd, action: String, vararg fields: Pair<String, Any?>) = Site.post("/api/ads/${ad.id}/manage", *fields, "token" to ad.token, "action" to action)
private fun words(e: Throwable) = (e as? SiteError)?.message ?: "That did not save. Check your signal and try again."

@Composable
fun HelpersScreen(close: () -> Unit) {
    val context = LocalContext.current
    var helpers by remember { mutableStateOf<List<Helper>?>(null) }
    var failed by remember { mutableStateOf(false) }
    var mine by remember { mutableStateOf(emptyMap<String, MyAd>()) }
    LaunchedEffect(Account.key) {
        runCatching {
            JSONArray(Site.fetch("/api/docs/listings")).objects().mapNotNull { r -> (r.optJSONObject("data") ?: r).takeIf { it.str("cat") == "services" && it.str("title").isNotEmpty() && !it.optBoolean("sold") && !it.optBoolean("pending") && it.str("flag").isEmpty() }?.let { Helper(r.str("id"), it) } }.sortedByDescending { it.ts }
        }.onSuccess { helpers = it }.onFailure { failed = true }
        if (Account.signedIn) mine = Site.mine()?.ads.orEmpty().associateBy { it.id }
    }
    OverScreen("Camp Helpers", close) {
        WideButton("Post your service", Icons.Filled.AddCircle) { App.sheet = Sheet.PostService }
        if (Account.signedIn) WideButton("Change or delete my services", Icons.Filled.Edit, strong = false) { App.sheet = Sheet.MyAds }
        val list = helpers
        if (list == null) Waiting(failed, "The list did not load. Check your signal and open this again.")
        else if (list.isEmpty()) Body("Nobody listed yet. Deliver water, fix rigs, give rides or walk dogs? Post it free.", color = Look.quiet)
        for (h in list.orEmpty()) Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(8.dp)) {
            Text(h.title, fontSize = 17.sp, fontWeight = FontWeight.Bold)
            Small(listOf(kindName(h.kind), h.price).filter { it.isNotEmpty() && it.lowercase() != "ask" }.joinToString(" · "), weight = FontWeight.SemiBold)
            if (h.text.isNotEmpty()) Body(h.text)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                if (h.phone.isNotEmpty()) { WideButton("Call", Icons.Filled.Call, Modifier.weight(1f)) { context.dial(h.phone) }; WideButton("Text", Icons.Filled.Sms, Modifier.weight(1f), strong = false) { context.openAny("smsto:" + h.phone) } }
                WideButton(if (h.phone.isEmpty()) "Message" else "More", Icons.AutoMirrored.Filled.OpenInNew, Modifier.weight(1f), strong = h.phone.isEmpty()) { context.openWeb(Site.BASE + "/?l=" + h.id) }
            }
            mine[h.id]?.let { ad -> WideButton("Edit my listing", Icons.Filled.Edit, strong = false) { App.sheet = Sheet.EditAd(ad) } }
        }
        Small("These are campers and locals, not businesses this guide has checked. Agree on the price before the work starts.")
    }
}

// Change, pause or delete what you posted, from any phone you are signed in on.
@Composable
fun MyAdsScreen(close: () -> Unit) {
    val scope = rememberCoroutineScope()
    var ads by remember { mutableStateOf<List<MyAd>?>(null) }
    var note by remember { mutableStateOf("") }
    var deleting by remember { mutableStateOf<MyAd?>(null) }
    suspend fun load() { if (!Account.signedIn) { ads = emptyList(); return }; val got = Site.mine(); if (got == null) note = "Your list did not load. Check your signal and open this again." else { ads = got.ads; note = "" } }
    fun act(ad: MyAd, action: String) = scope.launch { runCatching { manage(ad, action) }.onSuccess { load() }.onFailure { note = words(it) } }
    LaunchedEffect(Account.key) { load() }
    OverScreen("My ads and services", close) {
        AccountBox("Sign in to see and change what you posted.")
        if (note.isNotEmpty()) Body(note, color = alarm, weight = FontWeight.SemiBold)
        if (!Account.signedIn) return@OverScreen
        if (ads == null) Waiting(note.isNotEmpty(), "") else if (ads!!.isEmpty()) Body("Nothing posted with this email yet.", color = Look.quiet)
        for (ad in ads.orEmpty()) Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(9.dp)) {
            Text(ad.title, fontSize = 17.sp, fontWeight = FontWeight.Bold)
            Small(listOf(if (ad.service) "Service" else "For sale", ad.data.str("price"), ad.state).filter { it.isNotEmpty() }.joinToString(" · "))
            WideButton("Change it", Icons.Filled.Edit) { App.sheet = Sheet.EditAd(ad) }
            if (ad.data.optBoolean("pending")) WideButton("Put it up now", Icons.Filled.Check, strong = false) { act(ad, "confirm") }
            else if (ad.data.optBoolean("sold")) WideButton(if (ad.service) "Show it again" else "Not sold: show it again", Icons.AutoMirrored.Filled.Undo, strong = false) { act(ad, "unsold") }
            else WideButton(if (ad.service) "Pause it" else "Mark it sold", if (ad.service) Icons.Filled.Pause else Icons.Filled.Sell, strong = false) { act(ad, "sold") }
            WideButton("Delete it", Icons.Filled.Delete, strong = false, tint = alarm) { deleting = ad }
        }
        WideButton("Post a service", Icons.Filled.AddCircle, strong = false) { App.sheet = Sheet.PostService }
    }
    deleting?.let { ad -> Sure("Delete \"${ad.title}\" and its photos? This cannot be undone.", "Delete it", close = { deleting = null }) { act(ad, "delete") } }
}

// Change the words on one of your own ads or services.
@Composable
fun EditAdScreen(ad: MyAd, close: () -> Unit) {
    val scope = rememberCoroutineScope()
    var title by remember { mutableStateOf(ad.title) }
    var price by remember { mutableStateOf(ad.data.str("price")) }
    var details by remember { mutableStateOf(ad.data.str("text")) }
    var phone by remember { mutableStateOf(ad.data.str("phone")) }
    var kind by remember { mutableStateOf(ad.data.str("kind").ifEmpty { "other" }) }
    var saving by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    OverScreen("Change it", close) {
        TypeBox(if (ad.service) "What you offer" else "Title", title, { title = it }, wrong = note.isNotEmpty() && title.trim().length < 2)
        TypeBox("Price", price, { price = it })
        if (ad.service) { Small("Kind of service", weight = FontWeight.SemiBold); Chips(serviceKinds, kind) { kind = it }; TypeBox("Phone to show (optional)", phone, { phone = it }, keys = KeyboardType.Phone) }
        TypeBox("Details", details, { details = it }, lines = 5)
        if (note.isNotEmpty()) Small(note, color = alarm, weight = FontWeight.SemiBold)
        WideButton(if (saving) "Saving…" else "Save changes", Icons.Filled.Check, enabled = !saving) {
            if (title.trim().length < 2) note = "Give it a short title." else scope.launch {
                saving = true
                // Everything not on this screen goes back as it was.
                val same = listOf("area", "cat", "run", "from", "to", "amount").filter { ad.data.has(it) && !ad.data.isNull(it) }.map { it to ad.data.get(it) as Any? }
                runCatching { manage(ad, "update", *same.toTypedArray(), "title" to title.trim(), "price" to price.trim(), "text" to details.trim(), "phone" to phone.trim(), "kind" to kind) }.onSuccess { close() }.onFailure { note = words(it) }
                saving = false
            }
        }
    }
}

private val areas = listOf("town" to "In town", "lpsouth" to "La Posa South", "lpnorth" to "La Posa North", "lpwest" to "La Posa West", "lptyson" to "La Posa Tyson Wash", "hijolly" to "Hi Jolly", "plomosa" to "Plomosa Road", "domerock" to "Dome Rock",
    "scaddan" to "Scaddan Wash", "roadrunner" to "Road Runner", "other" to "Somewhere else")

// Post a Camp Helpers service, in three short pages.
@Composable
fun PostServiceScreen(close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val focus = LocalFocusManager.current
    val terms = rememberTerms()
    var step by remember { mutableIntStateOf(0) }
    var title by remember { mutableStateOf("") }
    var price by remember { mutableStateOf("") }
    var kind by remember { mutableStateOf("other") }
    var phone by remember { mutableStateOf("") }
    var area by remember { mutableStateOf("town") }
    var details by remember { mutableStateOf("") }
    var run by remember { mutableStateOf("winter") }
    var photos by remember { mutableStateOf(emptyList<Uri>()) }
    var sending by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var live by remember { mutableStateOf<Boolean?>(null) }
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.PickMultipleVisualMedia(3)) { if (it.isNotEmpty()) photos = it.take(3) }
    fun send() = scope.launch {
        sending = true; note = ""
        runCatching {
            val ids = photos.mapNotNull { uri -> withContext(Dispatchers.IO) { shrink(context, uri, 1600, 80) }?.let { Site.upload(it) } }
            val fields = arrayListOf<Pair<String, Any?>>("title" to title.trim(), "price" to price.trim(), "cat" to "services", "area" to area, "text" to details.trim(), "run" to run, "photos" to JSONArray(ids), "email" to Account.email, "kind" to kind, "phone" to phone.trim())
            Regex("\\d+(\\.\\d+)?").find(price.replace(",", ""))?.value?.toDoubleOrNull()?.let { fields += "amount" to it } ?: if (price.lowercase().contains("free")) fields += "amount" to 0 else Unit
            Site.post("/api/ads", *fields.toTypedArray())
        }.onSuccess { live = it.optBoolean("live") }.onFailure { note = words(it) }
        sending = false
    }
    OverScreen("Post a service", close) {
        if (live != null) {
            Heading(if (live == true) "Your service is up" else "Almost done: check your email")
            Body(if (live == true) "Change it, pause it or delete it any time: tap the person button at the top of the Guide, then My ads and services." else "We sent a link to ${Account.email}. Tap it to publish your service. Nothing in your inbox? Check spam.")
            WideButton("Done", Icons.Filled.Check, onClick = close)
            return@OverScreen
        }
        Small("Step ${step + 1} of 3", weight = FontWeight.SemiBold)
        when (step) {
            0 -> {
                TypeBox("What you offer", title, { title = it }, wrong = note.isNotEmpty() && title.trim().length < 2); Small("Like: Water delivery to your camp")
                Small("Kind of service", weight = FontWeight.SemiBold); Chips(serviceKinds, kind) { kind = it }
                TypeBox("Price", price, { price = it }); Small("Like: $20 a fill, or ask")
                TypeBox("Phone to show (optional)", phone, { phone = it }, keys = KeyboardType.Phone); Small("Shown on the listing so campers can call or text.")
            }
            1 -> {
                TypeBox("Details", details, { details = it }, lines = 4)
                Small("Where", weight = FontWeight.SemiBold); Chips(areas, area) { area = it }
                Small("When should it show", weight = FontWeight.SemiBold); Chips(listOf("winter" to "Winter season, Sept 15 to April 15", "year" to "Year round"), run) { run = it }
            }
            else -> {
                if (photos.isNotEmpty()) Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { for (p in photos) AsyncImage(p, "Your photo", Modifier.weight(1f).height(110.dp).clip(RoundedCornerShape(10.dp)), contentScale = ContentScale.Crop) }
                WideButton(if (photos.isEmpty()) "Add up to 3 photos (optional)" else "Choose different photos", Icons.Filled.PhotoLibrary, strong = false) { pick.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
                AccountBox("Messages from campers are forwarded to it.", note.startsWith("Sign in"))
                TermsLine("posting")
            }
        }
        if (note.isNotEmpty()) Small(note, color = alarm, weight = FontWeight.SemiBold)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            if (step > 0) WideButton("Back", modifier = Modifier.weight(1f), strong = false) { note = ""; step-- }
            WideButton(if (step < 2) "Next" else if (sending) "Posting…" else "Post my service", modifier = Modifier.weight(1f), enabled = !sending) {
                focus.clearFocus(); note = ""
                if (step == 0 && title.trim().length < 2) note = "Say what you offer, in a few words."
                else if (step < 2) step++
                else if (!Account.signedIn) note = "Sign in with your email first: enter it above, then the code we send."
                else terms { send() }
            }
        }
    }
}
