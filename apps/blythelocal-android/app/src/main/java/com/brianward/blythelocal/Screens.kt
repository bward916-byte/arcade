package com.brianward.blythelocal

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.Icon
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import kotlinx.coroutines.launch

private fun openLink(context: Context, address: String) {
    try { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(address)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (e: Exception) { }
}

private fun share(context: Context, words: String) {
    val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, words)
    try { context.startActivity(Intent.createChooser(send, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (e: Exception) { }
}

private val postKinds = mapOf("pets" to "Lost and found pets", "jobs" to "Jobs", "help" to "Help", "ask" to "Question")

// The first tab: news stories and what neighbors posted, newest first.
@Composable
fun FeedScreen(nav: Nav, list: LazyListState) {
    val refresh = Refresher()
    LazyColumn(state = list, modifier = Modifier.fillMaxSize(), contentPadding = PaddingValues(horizontal = 14.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text(tr("Blythe Local"), color = Look.ink, fontWeight = FontWeight.ExtraBold, fontSize = 26.sp, modifier = Modifier.weight(1f))
                Surface(onClick = refresh, shape = CircleShape, color = Look.grey, modifier = Modifier.size(44.dp)) {
                    Box(contentAlignment = Alignment.Center) { Icon(Icons.Filled.Refresh, contentDescription = "Load again", tint = Look.ink) }
                }
                if (Account.signedIn) Surface(onClick = { nav.open(Screen.MessagesPage) }, shape = CircleShape, color = if (Store.unread > 0) Look.green else Look.grey, modifier = Modifier.padding(start = 8.dp).size(44.dp)) {
                    Box(contentAlignment = Alignment.Center) {
                        if (Store.unread > 0) Text(Store.unread.toString(), color = androidx.compose.ui.graphics.Color.White, fontWeight = FontWeight.Bold)
                        else Icon(Icons.Filled.Email, contentDescription = "Messages", tint = Look.ink)
                    }
                }
                Surface(onClick = { nav.open(Screen.AccountPage) }, shape = CircleShape, color = Look.green, modifier = Modifier.padding(start = 8.dp).size(44.dp)) {
                    Box(contentAlignment = Alignment.Center) { Icon(Icons.Filled.Person, contentDescription = "Your account", tint = androidx.compose.ui.graphics.Color.White) }
                }
            }
        }
        if (Store.savedCopy) item { Text(tr("No signal. Showing the last copy saved on this phone."), color = Look.soft, fontSize = 14.sp) }
        if (Store.failed) item {
            PaperCard {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(tr("Could not reach Blythe Local"), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                    Text(tr("Check your signal and try again."), color = Look.soft)
                    MainButton("Try again", onClick = refresh)
                }
            }
        }
        if (Store.news.isEmpty() && Store.loading) item { Text(tr("Loading…"), color = Look.soft) }
        if (Store.news.isEmpty() && !Store.loading && !Store.failed) item { Text(tr("Nothing posted yet."), color = Look.soft) }
        items(Store.news, key = { it.id }) { story -> StoryCard(story) { nav.open(Screen.StoryPage(story.id)) } }
    }
}

@Composable
private fun StoryCard(story: Story, onClick: () -> Unit) {
    PaperCard(onClick = onClick) {
        if (story.image.isNotEmpty()) AsyncImage(model = story.image, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxWidth().height(180.dp))
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            if (story.neighbor.isNotEmpty()) Tag(postKinds[story.kind] ?: "From a neighbor") else if (story.title.startsWith("California:")) Tag("California")
            if (story.waiting) Tag("Being checked", Look.soft)
            Text(story.title, color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
            if (story.body.isNotEmpty() && story.neighbor.isEmpty()) Text(story.body, color = Look.soft, fontSize = 15.sp, maxLines = 3, overflow = TextOverflow.Ellipsis)
            val who = if (story.neighbor.isEmpty()) "" else story.neighbor + (if (story.town.isEmpty()) "" else " · " + story.town) + " · "
            val said = if (story.replies.isEmpty()) "" else " · " + story.replies.size + (if (story.replies.size == 1) " comment" else " comments")
            Text(who + Site.stamp(story.ts) + said, color = Look.soft, fontSize = 13.sp)
        }
    }
}

// One story in full, with what people said under it.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun StoryScreen(id: String, nav: Nav) {
    val story = Store.news.firstOrNull { it.id == id }
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var up by remember(id) { mutableIntStateOf(-1) }
    var words by rememberSaveable(id) { mutableStateOf("") }
    var note by remember(id) { mutableStateOf("") }
    var busy by remember(id) { mutableStateOf(false) }
    var sent by remember(id) { mutableStateOf(listOf<Reply>()) }
    Column(Modifier.fillMaxSize()) {
        TopLine(if (story == null || story.neighbor.isEmpty()) "News" else story.neighbor, nav)
        if (story == null) { Text(tr("That post is no longer in the feed."), color = Look.soft, modifier = Modifier.padding(16.dp)); return@Column }
        // The thread that Helpful and comments go to. A news article gets one the first time someone uses it.
        suspend fun thread(): String = if (story.neighbor.isNotEmpty()) story.id.drop(1) else story.talk.ifEmpty { Site.articleThread(story.id) }
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (story.image.isNotEmpty()) AsyncImage(model = story.image, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxWidth().aspectRatio(1.6f).clip(RoundedCornerShape(16.dp)))
            Text(story.title, color = Look.ink, fontWeight = FontWeight.ExtraBold, fontSize = 22.sp)
            Text((if (story.town.isEmpty()) "" else story.town + " · ") + Site.stamp(story.ts), color = Look.soft, fontSize = 13.sp)
            for (part in story.body.split("\n").filter { it.isNotBlank() }) Text(part.trim(), color = Look.ink, fontSize = 17.sp, lineHeight = 25.sp)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                val count = if (up >= 0) up else story.up
                SoftButton(if (count > 0) "Helpful · $count" else "Helpful") {
                    scope.launch { try { up = Site.thanks(thread(), Account.key) } catch (e: Exception) { note = e.message ?: "" } }
                }
                if (story.link.startsWith("https://")) SoftButton("Read at the source") { openLink(context, story.link) }
                if (story.neighbor.isNotEmpty() && story.canMessage && !story.mine) MainButton("Message") { nav.open(if (Account.signedIn) Screen.ChatPage("", story.neighbor, post = story.id.drop(1)) else Screen.AccountPage) }
                if (story.person) SoftButton("View profile") { nav.open(Screen.PersonPage(story.neighbor)) }
                SoftButton("Share") { share(context, story.title + "\n" + story.shareUrl) }
            }
            Text(tr(if (story.replies.isEmpty() && sent.isEmpty()) "No comments yet" else "Comments"), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
            for (r in story.replies + sent) {
                PaperCard(Modifier.padding(start = (minOf(r.depth, 3) * 16).dp)) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text(r.name, color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 15.sp)
                            if (r.waiting) Tag("Being checked", Look.soft)
                        }
                        Text(r.text, color = Look.ink, fontSize = 16.sp)
                        if (r.ts > 0) Text(Site.stamp(r.ts), color = Look.soft, fontSize = 12.sp)
                    }
                }
            }
            if (Account.signedIn) {
                LabeledField("Add a comment", words, { words = it }, lines = 2)
                MainButton(if (busy) "Sending…" else "Send", enabled = !busy && words.trim().length >= 2) {
                    busy = true; note = ""
                    scope.launch {
                        try {
                            val text = words.trim()
                            Site.reply(thread(), text, Account.name.ifEmpty { "A neighbor" }, Account.key)
                            sent = sent + Reply("mine" + sent.size, Account.name.ifEmpty { "You" }, text, waiting = true)
                            words = ""
                        } catch (e: Exception) { note = e.message ?: "That did not work. Please try again." }
                        busy = false
                    }
                }
            } else {
                MainButton("Sign in to comment") { nav.open(Screen.AccountPage) }
            }
            if (note.isNotEmpty()) Text(note, color = Look.red, fontSize = 14.sp)
            Box(Modifier.height(12.dp))
        }
    }
}

private val marketTabs = listOf("sale" to "For sale", "services" to "Services", "needed" to "Service wanted", "rent" to "Rent and lease")
private val kindNames = mapOf("sale" to "For sale", "wanted" to "Wanted", "yardsale" to "Garage sale", "services" to "Service", "needed" to "Service wanted",
    "rent" to "Home for rent", "rentgear" to "Equipment for rent", "space" to "Commercial property", "handneed" to "Need a hand", "handoffer" to "Can lend a hand")

private fun inTab(l: Listing, tab: String) = when (tab) {
    "sale" -> l.kind in listOf("sale", "wanted", "yardsale")
    "rent" -> l.kind in listOf("rent", "rentgear", "space")
    else -> l.kind == tab
}

// The second tab: what people are selling, renting and offering.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun MarketScreen(nav: Nav, list: LazyListState) {
    var tab by rememberSaveable { mutableStateOf("sale") }
    val rows = Store.listings.filter { inTab(it, tab) }
    LazyColumn(state = list, modifier = Modifier.fillMaxSize(), contentPadding = PaddingValues(horizontal = 14.dp, vertical = 8.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        item { Text(tr("Market"), color = Look.ink, fontWeight = FontWeight.ExtraBold, fontSize = 26.sp) }
        item {
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                for ((id, name) in marketTabs) SoftButton(name, chosen = tab == id) { tab = id }
            }
        }
        if (tab != "sale") item {
            Text(tr(if (tab == "rent") "Posted by owners and neighbors; Blythe Local has not checked them. See a place in person before you pay a deposit." else "Free to list. Listings are not checked for licenses or insurance."), color = Look.soft, fontSize = 13.sp)
        }
        if (rows.isEmpty()) item {
            PaperCard {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text(tr(if (Store.loading) "Loading…" else "Nothing listed here yet"), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                    if (!Store.loading) Text(tr("Posting is free and takes a minute."), color = Look.soft)
                }
            }
        }
        items(rows, key = { it.id }) { l ->
            PaperCard(onClick = { nav.open(Screen.ListingPage(l.id)) }) {
                Row(Modifier.padding(12.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    if (l.photos.isNotEmpty()) AsyncImage(model = Site.photo(l.photos[0]), contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.size(92.dp).clip(RoundedCornerShape(12.dp)))
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) { Tag(kindNames[l.kind] ?: "For sale"); if (l.sold) Tag("Sold", Look.soft) }
                        Text(l.title, color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp, maxLines = 2, overflow = TextOverflow.Ellipsis)
                        if (l.price.isNotEmpty()) Text(l.price, color = Look.green, fontWeight = FontWeight.Bold, fontSize = 16.sp)
                        Text(listOf(l.area, Site.stamp(l.ts)).filter { it.isNotEmpty() }.joinToString(" · "), color = Look.soft, fontSize = 13.sp)
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun ListingScreen(id: String, nav: Nav) {
    val l = Store.listings.firstOrNull { it.id == id }
    val context = LocalContext.current
    Column(Modifier.fillMaxSize()) {
        TopLine(if (l == null) "Market" else kindNames[l.kind] ?: "For sale", nav)
        if (l == null) { Text(tr("That listing is no longer available."), color = Look.soft, modifier = Modifier.padding(16.dp)); return@Column }
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            for (p in l.photos) AsyncImage(model = Site.photo(p), contentDescription = null, contentScale = ContentScale.FillWidth, modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)))
            if (l.sold) Tag("Sold", Look.soft)
            Text(l.title, color = Look.ink, fontWeight = FontWeight.ExtraBold, fontSize = 22.sp)
            if (l.price.isNotEmpty()) Text(l.price, color = Look.green, fontWeight = FontWeight.Bold, fontSize = 20.sp)
            if (l.homeLine.isNotEmpty()) Text(l.homeLine, color = Look.ink, fontSize = 16.sp)
            Text(listOf(l.area, Site.stamp(l.ts)).filter { it.isNotEmpty() }.joinToString(" · "), color = Look.soft, fontSize = 13.sp)
            for (part in l.text.split("\n").filter { it.isNotBlank() }) Text(part.trim(), color = Look.ink, fontSize = 17.sp, lineHeight = 25.sp)
            if (l.addr.isNotEmpty()) Text(l.addr, color = Look.ink, fontSize = 16.sp)
            if (l.hours.isNotEmpty()) Text(l.hours, color = Look.ink, fontSize = 16.sp)
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                if (l.phone.isNotEmpty()) MainButton("Call " + l.phone) { openLink(context, "tel:" + l.phone.filter { it.isDigit() || it == '+' }) }
                if (l.id in Store.mine) Tag("Your listing", Look.soft)
                else if (!l.sold) MainButton("Message") { nav.open(if (Account.signedIn) Screen.ChatPage("", l.title, listing = l.id) else Screen.AccountPage) }
                SoftButton("Share") { share(context, l.title + "\n" + Site.link(l.id)) }
            }
            Box(Modifier.height(12.dp))
        }
    }
}

private const val aiWords = "Posts, comments, listings, reviews, events, suggestions, profile words and photos are sent to Anthropic, an outside AI company, to be checked, tidied up or translated. That includes photos in private messages, but not the words."

// Sign in with a code sent by email, the name others see, the language, and sign out.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun AccountScreen(nav: Nav) {
    val scope = rememberCoroutineScope()
    val context = LocalContext.current
    var email by rememberSaveable { mutableStateOf(Account.email) }
    var code by rememberSaveable { mutableStateOf("") }
    var sentTo by rememberSaveable { mutableStateOf("") }
    var name by rememberSaveable { mutableStateOf(Account.name) }
    var busy by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var good by remember { mutableStateOf("") }
    var deleting by remember { mutableStateOf(false) }
    fun doing(work: suspend () -> Unit) {
        busy = true; note = ""; good = ""
        scope.launch { try { work() } catch (e: Exception) { note = e.message ?: "That did not work. Please try again." }; busy = false }
    }
    Column(Modifier.fillMaxSize()) {
        TopLine("Your account", nav)
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (!Account.signedIn) {
                PaperCard {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        if (sentTo.isEmpty()) {
                            Text(tr("No password. We email you a six-digit code. Your email is never shown to anyone."), color = Look.soft, fontSize = 15.sp)
                            LabeledField("Your email", email, { email = it.trim() }, keyboard = KeyboardOptions(keyboardType = KeyboardType.Email))
                            Text(tr("AI checks what you post"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                            Text(tr(aiWords), color = Look.soft, fontSize = 13.sp)
                            MainButton(if (busy) "Sending…" else "I agree, email me a code", Modifier.fillMaxWidth(), enabled = !busy && email.contains("@")) {
                                doing { Site.sendCode(email); sentTo = email }
                            }
                            Text(tr("You can read everything without an account."), color = Look.soft, fontSize = 13.sp)
                        } else {
                            Text("We sent a code to $sentTo. It can take a minute.", color = Look.soft, fontSize = 15.sp)
                            LabeledField("The six-digit code", code, { code = it.filter { c -> c.isDigit() }.take(6) }, keyboard = KeyboardOptions(keyboardType = KeyboardType.Number))
                            MainButton(if (busy) "Checking…" else "Sign in", Modifier.fillMaxWidth(), enabled = !busy && code.length == 6) {
                                doing {
                                    val key = Site.useCode(sentTo, code)
                                    Account.signIn(key, sentTo)
                                    try { Account.rename(Site.alias(key)) } catch (e: Exception) { }
                                    name = Account.name
                                    code = ""; sentTo = ""
                                    Store.load(force = true)
                                }
                            }
                            SoftButton("Use a different email") { sentTo = ""; code = "" }
                        }
                    }
                }
            } else {
                PaperCard {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text(tr("Signed in as ") + Account.email, color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 17.sp)
                        LabeledField("The name others see", name, { name = it.take(40) })
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            MainButton(if (busy) "Saving…" else "Save name", enabled = !busy && name.trim().length >= 2) {
                                doing { Account.rename(Site.alias(Account.key, name.trim())); name = Account.name; good = "Saved." }
                            }
                            SoftButton("Sign out") { Account.signOut(); name = ""; Store.unread = 0; scope.launch { Store.load(force = true) } }
                        }
                        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            SoftButton("Messages") { nav.open(Screen.MessagesPage) }
                            SoftButton("My listings") { nav.open(Screen.MyListingsPage) }
                        }
                    }
                }
                AlertsCard()
                PaperCard {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text(tr("Delete my account"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                        if (!deleting) {
                            Text(tr("This hides your listings, photos, reviews, posts, events, messages, profile and name right away, and erases them for good after 14 days. Change your mind? Sign in again within 14 days and everything comes back."), color = Look.soft, fontSize = 14.sp)
                            SoftButton("Delete my account") { deleting = true }
                        } else {
                            Text(tr("Are you sure? Everything you posted is removed for good."), color = Look.red, fontSize = 14.sp)
                            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                MainButton(if (busy) "Deleting…" else "Yes, delete everything", enabled = !busy) {
                                    doing { Site.deleteAccount(Account.key); Account.signOut(); Account.forgetEmail(); name = ""; email = ""; deleting = false; Store.unread = 0; good = "Your account was deleted."; Store.load(force = true) }
                                }
                                SoftButton("Keep my account") { deleting = false }
                            }
                        }
                    }
                }
            }
            if (note.isNotEmpty()) Text(note, color = Look.red, fontSize = 14.sp)
            if (good.isNotEmpty()) Text(tr(good), color = Look.soft, fontSize = 14.sp)
            PaperCard {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(tr("Language for Directory, Explore and History"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        SoftButton("English", chosen = Account.lang != "es") { Account.choose("en") }
                        SoftButton("Español", chosen = Account.lang == "es") { Account.choose("es") }
                    }
                }
            }
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                SoftButton("Privacy") { openLink(context, Site.BASE + "/privacy") }
                SoftButton("Open the website") { openLink(context, Site.BASE) }
            }
            Box(Modifier.height(12.dp))
        }
    }
}

private val towns = listOf("Blythe", "Ehrenberg", "Ripley", "Palo Verde", "Mesa Verde", "Cibola")

// What the plus button opens: a post to the feed.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun PostScreen(nav: Nav) {
    val scope = rememberCoroutineScope()
    var words by rememberSaveable { mutableStateOf("") }
    var town by rememberSaveable { mutableStateOf("Blythe") }
    var busy by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var done by remember { mutableStateOf(false) }
    val photos = remember { mutableStateListOf<ByteArray>() }
    Column(Modifier.fillMaxSize()) {
        TopLine("Post something", nav)
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            if (done) {
                PaperCard {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text(tr("Thanks. It is being checked."), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                        Text(tr("It shows to everyone once it has been checked, usually within the hour."), color = Look.soft)
                        MainButton("Back to the feed") { nav.go(0) }
                    }
                }
            } else {
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    SoftButton("Sell or list something") { nav.back(); nav.open(Screen.ListingFormPage) }
                    SoftButton("Add an event") { nav.back(); nav.open(Screen.EventFormPage) }
                }
                LabeledField("What is happening?", words, { words = it.take(1500) }, lines = 5)
                PhotoRow(photos, 3)
                Text(tr("Where"), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    for (t in towns) SoftButton(t, chosen = town == t) { town = t }
                }
                MainButton(if (busy) "Posting…" else "Post", Modifier.fillMaxWidth(), enabled = !busy && words.trim().length >= 5) {
                    busy = true; note = ""
                    scope.launch {
                        try { Site.postFeed(words.trim(), town, Account.name.ifEmpty { "A neighbor" }, Account.key, uploadAll(photos)); done = true; Store.load(force = true) }
                        catch (e: Exception) { note = e.message ?: "That did not work. Please try again." }
                        busy = false
                    }
                }
                if (note.isNotEmpty()) Text(note, color = Look.red, fontSize = 14.sp)
            }
            Box(Modifier.height(12.dp))
        }
    }
}
