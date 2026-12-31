package com.brianward.quartzsitecampfire

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyListScope
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.MyLocation
import androidx.compose.material.icons.filled.NightsStay
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.launch

// One card on a guide page, with its spot and its number on the page's map.
data class PlaceItem(val list: CardList, val index: Int, val card: Card, val at: Pair<Double, Double>?, val number: Int?) {
    val id get() = list.id + "|" + index
    val words get() = card.title + " " + card.text + (card.menu?.let { " menu: " + it.words } ?: "")
}

@Composable
fun GuideScreen() {
    val top = App.path.lastOrNull()
    if (top != null) key(top) { GuidePageScreen(top) } else GuideFront()
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun Pull(work: suspend () -> Unit, content: @Composable () -> Unit) {
    var busy by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    PullToRefreshBox(busy, { scope.launch { busy = true; work(); busy = false } }, Modifier.fillMaxSize()) { content() }
}

@Composable
private fun GuideFront() {
    val context = LocalContext.current
    val guide = App.guide
    val asked = App.search.trim()
    val keyboard = LocalSoftwareKeyboardController.current
    Pull({ refreshGuide(context) }) {
        LazyColumn(Modifier.fillMaxSize(), rememberSaveableList("front"), PaddingValues(16.dp, 6.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
            item(key = "search") {
                Row(verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    TypeBox("Search the guide", App.search, { App.search = it }, Modifier.weight(1f), action = ImeAction.Search) { keyboard?.hide() }
                    RoundButton(Icons.Filled.AccountCircle, if (Account.signedIn) "Your account, signed in" else "Your account, sign in") { App.sheet = Sheet.Account }
                    RoundButton(Icons.Filled.Info, "About this app") { App.sheet = Sheet.About }
                }
            }
            when {
                guide == null -> item { Waiting(App.failed, "The guide did not load. Check your signal and pull down to try again.") }
                asked.isEmpty() -> front(guide)
                else -> results(guide, asked)
            }
            item(key = "suggest") { SuggestRow() }
        }
    }
}

// Each list keeps its place for as long as the app is open, so coming back from a page lands where you left.
private val listPlaces = HashMap<String, androidx.compose.foundation.lazy.LazyListState>()
@Composable fun rememberSaveableList(key: String) = remember(key) { listPlaces.getOrPut(key) { androidx.compose.foundation.lazy.LazyListState() } }

@Composable
fun Waiting(failed: Boolean, words: String) {
    if (failed) Body(words, color = Look.quiet) else Box(Modifier.fillMaxWidth().padding(40.dp), Alignment.Center) { CircularProgressIndicator(color = Look.primary) }
}

@Composable
fun SuggestRow() = Column(Modifier.padding(top = 6.dp), Arrangement.spacedBy(8.dp)) {
    WideButton("Suggest a fix or a missing place", Icons.Filled.EditNote, strong = false) { App.sheet = Sheet.Suggest }
    Small("No account needed. Each suggestion is checked before the guide changes.")
}

private fun LazyListScope.front(guide: Guide) {
    item(key = "banner") { DesertBanner("Quartzsite Guide", height = 116.dp) }
    item(key = "quick") {
        Row(Modifier.height(IntrinsicSize.Min), Arrangement.spacedBy(10.dp)) {
            Quick("Am I on BLM land?", Icons.Filled.MyLocation, Look.primary, Modifier.weight(1f)) { App.land() }
            if (guide.late != null) Quick("Arriving late?", Icons.Filled.NightsStay, Look.late, Modifier.weight(1f)) { App.sheet = Sheet.Late }
        }
    }
    item(key = "today") { TodayCard(guide.shows + guide.calendar) }
    item(key = "helpers") {
        Row(Modifier.fillMaxWidth().card().clickable(role = Role.Button) { App.sheet = Sheet.Helpers }.padding(11.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
            GuideIcon("heart", Look.accent, 44.dp)
            Column(Modifier.weight(1f)) { Text("Camp Helpers", fontSize = 17.sp, fontWeight = FontWeight.Bold); Small("Campers and locals who can help") }
            Icon(Icons.Filled.ChevronRight, null, tint = Look.quiet)
        }
    }
    for (group in guide.pages) item(key = group.name) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Heading(group.name)
            Tiles(group.items, guide)
        }
    }
}

@Composable
private fun Quick(title: String, icon: ImageVector, tint: Color, modifier: Modifier, onClick: () -> Unit) {
    Row(modifier.fillMaxHeight().heightIn(min = 58.dp).clip(RoundedCornerShape(14.dp)).background(tint).clickable(role = Role.Button, onClick = onClick).padding(10.dp, 8.dp),
        Arrangement.spacedBy(9.dp, Alignment.CenterHorizontally), Alignment.CenterVertically) {
        Icon(icon, null, Modifier.size(23.dp), tint = Color.White)
        Text(title, color = Color.White, fontSize = 15.sp, fontWeight = FontWeight.Bold)
    }
}

// Tiles three across, or two when the phone's text is set very large.
@Composable
fun Tiles(pages: List<GuidePage>, guide: Guide) {
    val context = LocalContext.current
    val across = if (LocalDensity.current.fontScale > 1.45f) 2 else 3
    Column(verticalArrangement = Arrangement.spacedBy(9.dp)) {
        for (row in pages.chunked(across)) Row(Modifier.height(IntrinsicSize.Min), Arrangement.spacedBy(9.dp)) {
            for (page in row) {
                val tint = Look.hex(guide.group(page.id)?.color ?: "")
                Column(Modifier.weight(1f).fillMaxHeight().card(14.dp).clickable(role = Role.Button) { if (page.web.isNotEmpty()) context.openWeb(Site.BASE + page.web) else App.page(page.id) }.padding(5.dp, 10.dp),
                    Arrangement.spacedBy(5.dp), Alignment.CenterHorizontally) {
                    GuideIcon(page.icon, tint)
                    Text(page.title, fontSize = 13.sp, lineHeight = 16.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center, maxLines = 3, overflow = TextOverflow.Ellipsis)
                    Text(guide.line(page), fontSize = 12.sp, lineHeight = 15.sp, color = Look.quiet, textAlign = TextAlign.Center, maxLines = 2)
                }
            }
            repeat(across - row.size) { Spacer(Modifier.weight(1f)) }
        }
    }
}

// What the search finds: the pages whose name fits, then every place or card that mentions it.
private fun LazyListScope.results(guide: Guide, asked: String) {
    val finder = GuideSearch(asked, guide.syn, guide.stop)
    val plain = asked.lowercase()
    fun fits(words: String) = if (finder.isEmpty) words.lowercase().contains(plain) else finder.matches(words)
    val pages = guide.pages.flatMap { it.items }.filter { fits(it.title + " " + if (it.id == "weather") guide.weather?.searchText ?: "" else "") }
    val lists = guide.lists.map { l ->
        l to l.cards.mapIndexedNotNull { i, c -> if (fits(c.title + " " + c.text + " " + l.label + " " + (c.menu?.words ?: ""))) PlaceItem(l, i, c, guide.spots[c.title], null) else null }
    }.filter { it.second.isNotEmpty() }
    if (pages.isEmpty() && lists.isEmpty()) item { Body("Nothing in the guide matches.", color = Look.quiet) }
    if (pages.isNotEmpty()) item { Tiles(pages, guide) }
    for ((list, found) in lists) {
        item(key = "h:" + list.id) { Text(list.label, fontSize = 17.sp, fontWeight = FontWeight.Bold) }
        items(found, key = { it.id }) { PlaceCard(it, guide, Look.accent) }
    }
}

// What is on today. When nothing is left today it shows the next day that has something.
@Composable
private fun TodayCard(shows: List<Show>) {
    var found by remember(shows.size) { mutableStateOf(DayBook.next(shows, emptyList())) }
    LaunchedEffect(shows.size) {
        coroutineScope {
            val feed = async { Site.showFeed() }; val news = async { Site.datedAlerts() }
            val f = feed.await()
            val fresh = shows.map { s -> f.dates[s.name]?.let { d -> s.copy(whenText = d.whenText.ifEmpty { s.whenText }, sure = d.sure || s.sure, start = d.start, end = d.end) } ?: s }
            val extra = f.extra.map { Show(emptyList(), it.title, it.whenText, it.place, true, "", it.start, it.end) }
            found = DayBook.next(fresh + extra, news.await())
        }
    }
    val (offset, items) = found ?: return
    Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Look.night).padding(14.dp), Arrangement.spacedBy(10.dp)) {
        Text(DayBook.heading(offset), color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold)
        for (item in items.take(4)) Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(item.time, Modifier.width(78.dp), color = Look.gold, fontSize = 15.sp, fontWeight = FontWeight.Bold)
            Column(Modifier.weight(1f)) {
                Text(item.name, color = Color.White, fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
                if (item.place.isNotEmpty()) Text(item.place, color = Color(0xDDFFFFFF), fontSize = 13.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }
        Box(Modifier.fillMaxWidth().heightIn(min = 44.dp).clip(RoundedCornerShape(12.dp)).background(Look.gold).clickable(role = Role.Button) { App.calendar() }, Alignment.Center) {
            Text(if (items.size > 4) "See all ${items.size} and the calendar" else "See the whole calendar", color = Look.ink, fontSize = 15.sp, fontWeight = FontWeight.Bold)
        }
    }
}
