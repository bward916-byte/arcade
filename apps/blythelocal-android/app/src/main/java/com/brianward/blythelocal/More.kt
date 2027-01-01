package com.brianward.blythelocal

import android.app.DatePickerDialog
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.SnapshotStateList
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.util.Calendar

// A chosen photo made small enough to send: at most 1600 across, as a JPEG.
private fun shrink(context: Context, uri: Uri): ByteArray? = try {
    val bitmap: Bitmap? = if (Build.VERSION.SDK_INT >= 28) {
        ImageDecoder.decodeBitmap(ImageDecoder.createSource(context.contentResolver, uri)) { decoder, info, _ ->
            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            val big = maxOf(info.size.width, info.size.height)
            if (big > 1600) { val k = 1600f / big; decoder.setTargetSize((info.size.width * k).toInt().coerceAtLeast(1), (info.size.height * k).toInt().coerceAtLeast(1)) }
        }
    } else {
        context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, BitmapFactory.Options().apply { inSampleSize = 2 }) }
    }
    if (bitmap == null) null else ByteArrayOutputStream().also { bitmap.compress(Bitmap.CompressFormat.JPEG, 82, it) }.toByteArray()
} catch (e: Exception) { null }

// The photos chosen for a post or listing, with a button to add one and one to take each off.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun PhotoRow(photos: SnapshotStateList<ByteArray>, limit: Int) {
    val context = LocalContext.current
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null && photos.size < limit) shrink(context, uri)?.let { photos.add(it) }
    }
    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        photos.forEachIndexed { i, bytes ->
            val picture = remember(bytes) { BitmapFactory.decodeByteArray(bytes, 0, bytes.size)?.asImageBitmap() }
            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(4.dp)) {
                if (picture != null) Image(bitmap = picture, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.size(96.dp).clip(RoundedCornerShape(12.dp)))
                SoftButton("Remove") { if (i < photos.size) photos.removeAt(i) }
            }
        }
        if (photos.size < limit) SoftButton("Add a photo") { pick.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
    }
}

suspend fun uploadAll(photos: List<ByteArray>): List<String> { val ids = ArrayList<String>(); for (p in photos) ids.add(Site.uploadPhoto(p)); return ids }

// Your conversations, newest first.
@Composable
fun MessagesScreen(nav: Nav) {
    var rows by remember { mutableStateOf<List<Conversation>?>(null) }
    var note by remember { mutableStateOf("") }
    LaunchedEffect(Unit) {
        while (true) {
            try { rows = Site.inbox(Account.key).sortedByDescending { it.ts }; Store.unread = rows?.sumOf { it.unread } ?: 0; note = "" }
            catch (e: Exception) { if (rows == null) note = e.message ?: tr("Could not load your messages.") }
            delay(15000)
        }
    }
    Column(Modifier.fillMaxSize()) {
        TopLine("Messages", nav)
        LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(horizontal = 14.dp, vertical = 4.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (note.isNotEmpty()) item { Text(note, color = Look.red) }
            if (rows == null && note.isEmpty()) item { Text(tr("Loading…"), color = Look.soft) }
            if (rows?.isEmpty() == true) item {
                PaperCard { Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text(tr("No messages yet"), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                    Text(tr("Tap Message on a listing or a post to start one. Messages stay inside Blythe Local."), color = Look.soft)
                } }
            }
            items(rows ?: emptyList(), key = { it.id }) { c ->
                PaperCard(onClick = { nav.open(Screen.ChatPage(c.id, c.with.ifEmpty { tr("A neighbor") })) }) {
                    Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text(c.with.ifEmpty { tr("A neighbor") }, color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp)
                            if (c.unread > 0) Tag(c.unread.toString() + " " + tr("new"))
                        }
                        if (c.topic.isNotEmpty()) Text(c.topic, color = Look.soft, fontSize = 13.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        val last = c.messages.lastOrNull()
                        if (last != null) Text((if (last.mine) tr("You") + ": " else "") + last.text.ifEmpty { tr("Photo") }, color = Look.ink, fontSize = 15.sp, maxLines = 2, overflow = TextOverflow.Ellipsis)
                        if (c.ts > 0) Text(Site.stamp(c.ts), color = Look.soft, fontSize = 12.sp)
                    }
                }
            }
        }
    }
}

// One conversation. A new one has no thread yet: the first message starts it.
@Composable
fun ChatScreen(page: Screen.ChatPage, nav: Nav) {
    val scope = rememberCoroutineScope()
    var thread by rememberSaveable { mutableStateOf(page.thread) }
    var chat by remember { mutableStateOf<Conversation?>(null) }
    var words by rememberSaveable { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    val list = rememberLazyListState()
    LaunchedEffect(thread) {
        while (true) {
            if (thread.isNotEmpty()) try { Site.openChat(Account.key, thread)?.let { chat = it } } catch (e: Exception) { }
            delay(5000)
        }
    }
    val lines = chat?.messages ?: emptyList()
    LaunchedEffect(lines.size) { if (lines.isNotEmpty()) list.scrollToItem(lines.size - 1) }
    Column(Modifier.fillMaxSize()) {
        TopLine(chat?.with?.ifEmpty { page.title } ?: page.title, nav)
        val topic = chat?.topic ?: ""
        if (topic.isNotEmpty()) Text(topic, color = Look.soft, fontSize = 13.sp, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.padding(horizontal = 16.dp))
        LazyColumn(state = list, modifier = Modifier.weight(1f).fillMaxWidth(), contentPadding = PaddingValues(horizontal = 14.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            if (lines.isEmpty()) item { Text(tr(if (thread.isEmpty()) "Say hello. Your email is never shown." else "Loading…"), color = Look.soft) }
            items(lines.size) { i ->
                val m = lines[i]
                Row(Modifier.fillMaxWidth(), horizontalArrangement = if (m.mine) Arrangement.End else Arrangement.Start) {
                    Surface(shape = RoundedCornerShape(18.dp), color = if (m.mine) Look.green else Look.grey, modifier = Modifier.widthIn(max = 300.dp)) {
                        Column(Modifier.padding(horizontal = 12.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            if (m.photo.isNotEmpty() && m.photoState != "held") AsyncImage(model = Site.photo(m.photo), contentDescription = null, contentScale = ContentScale.FillWidth, modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)))
                            if (m.text.isNotEmpty()) Text(m.text, color = if (m.mine) Color.White else Look.ink, fontSize = 16.sp)
                        }
                    }
                }
            }
        }
        if (note.isNotEmpty()) Text(note, color = Look.red, fontSize = 14.sp, modifier = Modifier.padding(horizontal = 14.dp))
        if (chat?.closed == true) Text(tr("This conversation is closed."), color = Look.soft, modifier = Modifier.padding(14.dp))
        else Column(Modifier.padding(horizontal = 14.dp, vertical = 6.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            LabeledField("Message", words, { words = it.take(1000) }, lines = 1)
            MainButton(if (busy) "Sending…" else "Send", Modifier.fillMaxWidth(), enabled = !busy && words.trim().isNotEmpty()) {
                busy = true; note = ""
                scope.launch {
                    try {
                        val id = Site.send(Account.key, words.trim(), Account.name.ifEmpty { "A neighbor" }, thread = thread, listing = if (thread.isEmpty()) page.listing else "", post = if (thread.isEmpty()) page.post else "", to = if (thread.isEmpty()) page.to else "")
                        words = ""
                        if (id.isNotEmpty()) thread = id
                        Site.openChat(Account.key, thread)?.let { chat = it }
                    } catch (e: Exception) { note = e.message ?: tr("That did not work. Please try again.") }
                    busy = false
                }
            }
        }
    }
}

private val listingKinds = listOf("other" to "For sale", "vehicles" to "Vehicle", "home" to "Home and furniture", "farm" to "Farm and tools", "livestock" to "Livestock and poultry", "produce" to "Eggs and produce", "free" to "Free",
    "wanted" to "Wanted", "services" to "Service", "needed" to "Service wanted", "rent" to "Home for rent")
private val towns = listOf("Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola")

// Sell, rent, offer or ask for something.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun ListingFormScreen(nav: Nav) {
    val scope = rememberCoroutineScope()
    var kind by rememberSaveable { mutableStateOf("other") }
    var title by rememberSaveable { mutableStateOf("") }
    var price by rememberSaveable { mutableStateOf("") }
    var text by rememberSaveable { mutableStateOf("") }
    var area by rememberSaveable { mutableStateOf("Blythe") }
    val photos = remember { mutableStateListOf<ByteArray>() }
    var busy by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var done by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxSize()) {
        TopLine("List something", nav)
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (done) {
                PaperCard { Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(tr("Your listing is posted"), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                    Text(tr("Others will see it once it has been checked, usually in under a minute. Change or remove it under My listings."), color = Look.soft)
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        MainButton("See Market") { nav.go(1) }
                        SoftButton("My listings") { nav.stack.clear(); nav.open(Screen.MyListingsPage) }
                    }
                } }
            } else {
                Text(tr("What kind"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    for ((id, name) in listingKinds) SoftButton(name, chosen = kind == id) { kind = id }
                }
                LabeledField("Title", title, { title = it.take(80) })
                if (kind != "wanted" && kind != "needed") LabeledField(if (kind == "rent") "Rent a month" else "Price", price, { price = it.take(40) })
                LabeledField("Details", text, { text = it.take(1500) }, lines = 4)
                Text(tr("Where"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    for (t in towns) SoftButton(t, chosen = area == t) { area = t }
                }
                Text(tr("Photos"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                PhotoRow(photos, 3)
                MainButton(if (busy) "Posting…" else "Post it", Modifier.fillMaxWidth(), enabled = !busy && title.trim().length >= 3) {
                    busy = true; note = ""
                    scope.launch {
                        try {
                            val fields = JSONObject().put("title", title.trim()).put("text", text.trim()).put("area", area).put("cat", kind).put("price", price.trim())
                            if (kind == "services") fields.put("run", "year") else fields.put("run", "dates").put("from", Site.today()).put("to", Site.dayPlus(if (kind == "rent") 90 else 30))
                            fields.put("photos", JSONArray(uploadAll(photos)))
                            Site.postListing(Account.key, fields)
                            done = true
                            Store.load(force = true)
                        } catch (e: Exception) { note = e.message ?: tr("That did not work. Please try again.") }
                        busy = false
                    }
                }
                if (note.isNotEmpty()) Text(note, color = Look.red, fontSize = 14.sp)
                Text(tr("Free to list. People reach you by message inside Blythe Local, so there is no need to give a phone number."), color = Look.soft, fontSize = 13.sp)
            }
            Box(Modifier.height(12.dp))
        }
    }
}

// Add something with a date to the Calendar.
@Composable
fun EventFormScreen(nav: Nav) {
    val scope = rememberCoroutineScope()
    val context = LocalContext.current
    var title by rememberSaveable { mutableStateOf("") }
    var day by rememberSaveable { mutableStateOf(Site.today()) }
    var time by rememberSaveable { mutableStateOf("") }
    var where by rememberSaveable { mutableStateOf("") }
    var text by rememberSaveable { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var done by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxSize()) {
        TopLine("Add an event", nav)
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (done) {
                PaperCard { Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(tr("Added. It shows to others once it has been checked."), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                    MainButton("Back to the feed") { nav.go(0) }
                } }
            } else {
                Text(tr("Anything local with a date: games, fundraisers, meetings, classes, clinics."), color = Look.soft)
                LabeledField("What it is", title, { title = it.take(80) })
                Text(tr("Day"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                SoftButton(day) {
                    val parts = day.split("-").mapNotNull { it.toIntOrNull() }
                    val now = Calendar.getInstance()
                    val picker = DatePickerDialog(context, { _, y, m, d -> day = "%04d-%02d-%02d".format(y, m + 1, d) },
                        parts.getOrNull(0) ?: now.get(Calendar.YEAR), (parts.getOrNull(1) ?: (now.get(Calendar.MONTH) + 1)) - 1, parts.getOrNull(2) ?: now.get(Calendar.DAY_OF_MONTH))
                    picker.datePicker.minDate = System.currentTimeMillis() - 1000
                    picker.show()
                }
                LabeledField("Time, like Saturday 6 pm", time, { time = it.take(60) })
                LabeledField("Where", where, { where = it.take(80) })
                LabeledField("Details (cost, what to bring)", text, { text = it.take(400) }, lines = 3)
                MainButton(if (busy) "Adding…" else "Add it", Modifier.fillMaxWidth(), enabled = !busy && title.trim().length >= 3) {
                    busy = true; note = ""
                    scope.launch {
                        try {
                            Site.addEvent(JSONObject().put("title", title.trim()).put("day", day).put("when", time.trim()).put("where", where.trim()).put("text", text.trim()).put("name", Account.name).put("mkey", Account.key))
                            done = true
                        } catch (e: Exception) { note = e.message ?: tr("That did not work. Please try again.") }
                        busy = false
                    }
                }
                if (note.isNotEmpty()) Text(note, color = Look.red, fontSize = 14.sp)
            }
            Box(Modifier.height(12.dp))
        }
    }
}

// The listings you posted: mark one sold, put it back, or remove it.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun MyListingsScreen(nav: Nav) {
    val scope = rememberCoroutineScope()
    var rows by remember { mutableStateOf<List<OwnListing>?>(null) }
    var note by remember { mutableStateOf("") }
    var sure by remember { mutableStateOf("") }
    suspend fun load() { try { rows = Site.myListings(Account.key); note = "" } catch (e: Exception) { note = e.message ?: tr("That did not work. Please try again.") } }
    LaunchedEffect(Unit) { load() }
    Column(Modifier.fillMaxSize()) {
        TopLine("My listings", nav)
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (note.isNotEmpty()) Text(note, color = Look.red)
            if (rows == null && note.isEmpty()) Text(tr("Loading…"), color = Look.soft)
            if (rows?.isEmpty() == true) {
                Text(tr("You have no listings yet."), color = Look.soft)
                MainButton("List something") { nav.open(Screen.ListingFormPage) }
            }
            for (l in rows ?: emptyList()) {
                PaperCard {
                    Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text(l.title, color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp, modifier = Modifier.weight(1f, fill = false))
                            if (l.sold) Tag("Sold", Look.soft)
                            if (!l.held && l.waiting) Tag("Being checked", Look.soft)
                        }
                        if (l.held) {
                            Tag("Not shown to others", Look.red)
                            if (l.why.isNotEmpty()) Text(l.why, color = Look.red, fontSize = 14.sp)
                        }
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            SoftButton("See it") { nav.open(Screen.ListingPage(l.id)) }
                            SoftButton(if (l.sold) "Not sold after all" else "Mark as sold") { scope.launch { try { Site.manage(l, if (l.sold) "unsold" else "sold"); load(); Store.load(force = true) } catch (e: Exception) { note = e.message ?: "" } } }
                            SoftButton(if (sure == l.id) "Tap again to remove" else "Remove") {
                                if (sure != l.id) sure = l.id
                                else scope.launch { try { Site.manage(l, "delete"); sure = ""; load(); Store.load(force = true) } catch (e: Exception) { note = e.message ?: "" } }
                            }
                        }
                    }
                }
            }
            Box(Modifier.height(12.dp))
        }
    }
}

// A neighbor's profile: what they wrote about themselves, a Message button, and their posts.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun PersonScreen(name: String, nav: Nav) {
    var p by remember(name) { mutableStateOf<Person?>(null) }
    var note by remember(name) { mutableStateOf("") }
    LaunchedEffect(name) { try { p = Site.person(name) } catch (e: Exception) { note = tr("This profile could not be opened.") } }
    Column(Modifier.fillMaxSize()) {
        TopLine(name, nav)
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            val who = p
            if (who == null) { Text(note.ifEmpty { tr("Loading…") }, color = Look.soft); return@Column }
            val me = Account.signedIn && Account.name.equals(who.name, ignoreCase = true)
            PaperCard {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text(who.name, color = Look.ink, fontWeight = FontWeight.ExtraBold, fontSize = 22.sp)
                    val sub = listOf(who.town, if (who.since.isEmpty()) "" else tr("Here since") + " " + who.since).filter { it.isNotEmpty() }.joinToString(" · ")
                    if (sub.isNotEmpty()) Text(sub, color = Look.soft, fontSize = 14.sp)
                    if (who.bio.isNotEmpty()) Text(who.bio, color = Look.ink, fontSize = 16.sp)
                    if (who.work.isNotEmpty()) Text(tr("Work") + ": " + who.work, color = Look.ink, fontSize = 16.sp)
                    if (who.likes.isNotEmpty()) Text(tr("Likes") + ": " + who.likes, color = Look.ink, fontSize = 16.sp)
                    if (who.bio.isEmpty() && who.work.isEmpty() && who.likes.isEmpty()) Text(tr("Nothing written here yet."), color = Look.soft)
                    if (!me && who.canMessage) MainButton("Message") { nav.open(if (Account.signedIn) Screen.ChatPage("", who.name, to = who.name) else Screen.AccountPage) }
                }
            }
            Text(tr("Posts"), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
            if (who.posts.isEmpty()) Text(tr("No posts yet."), color = Look.soft)
            for (q in who.posts) {
                val inFeed = Store.news.any { it.id == "q" + q.id }
                PaperCard(onClick = if (inFeed) ({ nav.open(Screen.StoryPage("q" + q.id)) }) else null) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(q.text, color = Look.ink, fontSize = 16.sp)
                        if (q.ts > 0) Text(Site.stamp(q.ts), color = Look.soft, fontSize = 12.sp)
                    }
                }
            }
            Box(Modifier.height(12.dp))
        }
    }
}

// One email choice: what it is, a line about it, and its switch. Tapping anywhere on the row flips it.
@Composable
private fun AlertSwitch(title: String, words: String, on: Boolean, ready: Boolean, onChange: (Boolean) -> Unit) {
    Row(Modifier.fillMaxWidth().toggleable(value = on, enabled = ready, role = Role.Switch, onValueChange = onChange), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(tr(title), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 16.sp)
            Text(tr(words), color = Look.soft, fontSize = 13.sp)
        }
        Switch(checked = on, onCheckedChange = null, enabled = ready,
            colors = SwitchDefaults.colors(checkedThumbColor = Color.White, checkedTrackColor = Look.green, uncheckedThumbColor = Look.soft, uncheckedTrackColor = Look.grey, uncheckedBorderColor = Look.line))
    }
}

// The emails a person can ask for, the same four as the website. Each switch saves as soon as it is flipped.
@Composable
fun AlertsCard() {
    val scope = rememberCoroutineScope()
    var choices by remember { mutableStateOf<Alerts?>(null) }
    var words by rememberSaveable { mutableStateOf("") }
    var note by remember { mutableStateOf("") }
    var good by remember { mutableStateOf("") }
    LaunchedEffect(Account.key) {
        try { val a = Site.alerts(Account.key); choices = a; words = a.jobWords; note = "" }
        catch (e: Exception) { note = e.message ?: "That did not work. Please try again." }
    }
    fun save(kind: String, on: Boolean) {
        val before = choices ?: return
        choices = when (kind) { "roads" -> before.copy(roads = on); "replies" -> before.copy(replies = on); "news" -> before.copy(news = on); else -> before.copy(jobs = on) }
        note = ""; good = ""
        scope.launch {
            try { choices = Site.alerts(Account.key, JSONObject().put(kind, on)) }
            catch (e: Exception) { choices = before; note = e.message ?: "That did not work. Please try again." }
        }
    }
    PaperCard {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(tr("Email me about"), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp)
            val c = choices
            AlertSwitch("Road closures and safety alerts", "Crashes, closures, weather warnings. Four emails a day at most.", c?.roads == true, c != null) { save("roads", it) }
            AlertSwitch("Messages and replies to my posts", "A short note by email. The message or reply itself stays on the site.", c?.replies == true, c != null) { save("replies", it) }
            AlertSwitch("Daily news digest", "One email each morning with the new local stories.", c?.news == true, c != null) { save("news", it) }
            AlertSwitch("New job openings", "One email in the morning with the openings that came in. Leave the words empty for every one.", c?.jobs == true, c != null) { save("jobs", it) }
            LabeledField("Only jobs with these words (separate with commas)", words, { words = it.take(160) })
            SoftButton("Save") {
                if (choices != null) {
                    note = ""; good = ""
                    scope.launch {
                        try { val a = Site.alerts(Account.key, JSONObject().put("jobWords", words)); choices = a; words = a.jobWords; good = "Saved." }
                        catch (e: Exception) { note = e.message ?: "That did not work. Please try again." }
                    }
                }
            }
            if (note.isNotEmpty()) Text(tr(note), color = Look.red, fontSize = 14.sp)
            if (good.isNotEmpty()) Text(tr(good), color = Look.soft, fontSize = 14.sp)
        }
    }
}
