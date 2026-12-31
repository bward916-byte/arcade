package com.brianward.quartzsitecampfire

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.Handler
import android.os.Looper
import android.util.Patterns
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import androidx.core.location.LocationManagerCompat
import coil.compose.AsyncImage
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

// ---- Events: the shows and the calendar ----

@Composable
fun EventsScreen() {
    Column(Modifier.fillMaxSize()) {
        Segments(listOf("gather" to "Gatherings", "shows" to "Shows", "calendar" to "Calendar"), App.eventsPart, Modifier.padding(16.dp, 8.dp)) { App.eventsPart = it }
        if (App.eventsPart == "gather") { GatherList(); return@Column }
        val context = LocalContext.current
        val guide = App.guide
        Pull({ refreshGuide(context) }) {
            if (guide == null) Column(Modifier.padding(16.dp)) { Waiting(App.failed, "The show dates did not load. Check your signal and pull down to try again.") }
            else key(App.eventsPart) { if (App.eventsPart == "calendar") CalendarList(guide.shows + guide.calendar) else ShowList(guide.shows) }
        }
    }
}

@Composable
private fun ShowList(shows: List<Show>) = LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(16.dp, 2.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
    item { DesertBanner("Show season", "Gem, rock and RV shows all winter", "bigtop") }
    items(shows) { show ->
        Row(Modifier.fillMaxWidth().card().padding(13.dp), Arrangement.spacedBy(12.dp)) {
            Column(Modifier.width(62.dp).clip(RoundedCornerShape(9.dp)).border(1.dp, Look.line, RoundedCornerShape(9.dp)), horizontalAlignment = Alignment.CenterHorizontally) {
                Text(show.badge.getOrElse(0) { "" }, Modifier.fillMaxWidth().background(if (show.sure) Look.primary else Look.accent).padding(vertical = 3.dp), color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.ExtraBold, textAlign = TextAlign.Center, maxLines = 1)
                Text(show.badge.getOrElse(1) { "" }, Modifier.padding(2.dp, 6.dp), fontSize = 13.sp, fontWeight = FontWeight.ExtraBold, textAlign = TextAlign.Center, maxLines = 1)
            }
            Column(Modifier.weight(1f), Arrangement.spacedBy(4.dp)) {
                Text(show.name, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                Body(show.whenText, color = Look.primary, weight = FontWeight.SemiBold)
                Body(show.place, color = Look.quiet)
                Body(show.details)
                Small(if (show.sure) "Dates confirmed" else "Check the dates before you go", color = if (show.sure) Look.primary else Look.accent, weight = FontWeight.SemiBold)
            }
        }
    }
}

// The next 30 days, one heading per day that has something on.
@Composable
private fun CalendarList(shows: List<Show>) {
    var feed by remember { mutableStateOf(ShowFeed()) }
    var alerts by remember { mutableStateOf(emptyList<CalendarItem>()) }
    LaunchedEffect(Unit) { feed = Site.showFeed(); alerts = Site.datedAlerts() }
    val days = remember(shows, feed, alerts) {
        val all = shows.mapNotNull { s ->
            val d = feed.dates[s.name]; val st = d?.start ?: s.start
            if (st.length != 10) null else CalendarItem(s.name, d?.whenText?.ifEmpty { null } ?: s.whenText, s.place, st, maxOf(d?.end ?: s.end.ifEmpty { st }, st), false)
        }.toMutableList()
        fun known() = all.map { it.title.lowercase() }.toSet()
        known().let { k -> all += feed.extra.filter { it.title.lowercase() !in k } }
        known().let { k -> all += alerts.filter { it.title.lowercase() !in k } }      // an alert about a show already listed adds nothing
        (0 until 30).mapNotNull { offset ->
            val k = DayBook.key(offset)
            // Something that runs for weeks shows on its first day and on today, not on every day in between.
            val on = all.filter { it.start <= k && k <= it.end && (it.start == k || offset == 0) }.sortedBy { it.title }
            if (on.isEmpty()) null else k to on
        }
    }
    LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(16.dp, 2.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        if (days.isEmpty()) item { Body("Nothing with a date in the next 30 days yet.", color = Look.quiet) }
        for ((k, list) in days) {
            item(key = k) { Heading(if (k == DayBook.key(0)) "Today" else LocalDate.parse(k).format(DateTimeFormatter.ofPattern("EEEE, MMMM d", Locale.US)), Modifier.padding(top = 8.dp)) }
            item(key = "l$k") {
                Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(12.dp)) {
                    for (i in list) Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Body(i.title, weight = FontWeight.SemiBold)
                        if (i.whenText.isNotEmpty()) Small(i.whenText, color = Look.primary)
                        if (i.place.isNotEmpty()) Small(i.place)
                        if (i.fromAlerts) Small("From Alerts", color = Look.accent, weight = FontWeight.SemiBold) else if (i.start != i.end && i.start != k) Small("On now", color = Look.primary, weight = FontWeight.SemiBold)
                    }
                }
            }
        }
    }
}

// ---- Alerts ----

private class Kind(val name: String, val icon: ImageVector, val tint: Color)

// What an alert is about, for its icon. The automated posts say so in their id; anything else is read from its words.
private fun kindOf(post: AlertPost): Kind {
    val id = post.id; val t = post.text.lowercase()
    fun has(vararg words: String) = words.any { t.contains(it) }
    val red = Color(0xFFC62828); val orange = Color(0xFFD9690B); val blue = Color(0xFF1F6FC4); val teal = Color(0xFF14808A)
    return when {
        id.startsWith("cityalert") -> Kind("City alert", Icons.Filled.Campaign, red)
        id.startsWith("cf") || has("wildfire", "brush fire", "fire restriction", "evacuat") -> Kind("Fire", Icons.Filled.LocalFireDepartment, orange)
        id.startsWith("rd") || has("road closed", "road closure", "lanes closed", "lane closure", "crash", "detour", "i-10", "us-95", "highway ") -> Kind("Roads", Icons.Filled.DirectionsCar, Color(0xFF596680))
        id.startsWith("bw") || has("border wait", "port of entry") -> Kind("Border wait", Icons.Filled.Schedule, Color(0xFF4B4BB0))
        id.startsWith("fc") || has("forecast") -> Kind("Forecast", Icons.Filled.WbSunny, blue)
        id.startsWith("wx") -> when {
            has("wind", "dust") -> Kind("Wind and dust", Icons.Filled.Air, teal)
            has("flood", "rain", "thunderstorm") -> Kind("Rain and flooding", Icons.Filled.Thunderstorm, blue)
            has("heat") -> Kind("Heat", Icons.Filled.Thermostat, red)
            has("freeze", "frost", "cold") -> Kind("Cold", Icons.Filled.AcUnit, teal)
            else -> Kind("Weather alert", Icons.Filled.Warning, orange)
        }
        has("power outage", "outage", "water main", "boil water") -> Kind("Utilities", Icons.Filled.Bolt, Color(0xFF9A7400))
        has("wind advisory", "dust storm", "flash flood", "weather") -> Kind("Weather", Icons.Filled.Cloud, blue)
        else -> Kind("News", Icons.Filled.Newspaper, Look.accent)
    }
}

private object AlertBox { var posts by mutableStateOf(emptyList<AlertPost>()); var cams by mutableStateOf(emptyList<Cam>()); var loaded by mutableStateOf(false); var failed by mutableStateOf(false) }

@Composable
fun AlertsScreen() {
    val context = LocalContext.current
    suspend fun load() {
        runCatching { Site.alerts() }.onSuccess { AlertBox.posts = it; AlertBox.failed = false }.onFailure { AlertBox.failed = AlertBox.posts.isEmpty() }
        AlertBox.loaded = true
        AlertBox.cams = Site.cams()
    }
    LaunchedEffect(Unit) { load() }
    val now = remember(AlertBox.cams) { System.currentTimeMillis() }
    Pull({ load() }) {
        LazyColumn(Modifier.fillMaxSize(), rememberSaveableList("alerts"), PaddingValues(16.dp, 6.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            item(key = "banner") { DesertBanner("Alerts", "Weather warnings and local news", "storm") }
            // Small cameras on one slim row. A tap opens them full size, so the alerts stay at the top.
            if (AlertBox.cams.isNotEmpty()) item(key = "cams") {
                Row(Modifier.fillMaxWidth().card(14.dp).clickable(role = Role.Button) { App.sheet = Sheet.Cams(AlertBox.cams) }.padding(12.dp, 10.dp), Arrangement.spacedBy(6.dp), Alignment.CenterVertically) {
                    Icon(Icons.Filled.Videocam, null, Modifier.size(20.dp), tint = Look.accent)
                    Text("Traffic cameras", Modifier.weight(1f), color = Look.accent, fontSize = 15.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
                    for (cam in AlertBox.cams.take(3)) AsyncImage(cam.fresh(now), null, Modifier.size(52.dp, 38.dp).clip(RoundedCornerShape(7.dp)).background(Look.soft), contentScale = ContentScale.Crop)
                }
            }
            if (AlertBox.failed || !AlertBox.loaded && AlertBox.posts.isEmpty()) item { Waiting(AlertBox.failed, "The alerts did not load. Check your signal and pull down to try again.") }
            else if (AlertBox.posts.isEmpty()) item { Body("No alerts right now.", color = Look.quiet) }
            items(AlertBox.posts, key = { it.id }) { post ->
                val kind = remember(post) { kindOf(post) }
                val link = remember(post) { if (post.link.startsWith("http")) post.link else Patterns.WEB_URL.matcher(post.text).let { if (it.find()) it.group().let { u -> if (u.startsWith("http")) u else "https://$u" } else "" } }
                Column(Modifier.fillMaxWidth().card().padding(13.dp), Arrangement.spacedBy(8.dp)) {
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
                        Box(Modifier.size(32.dp).clip(CircleShape).background(kind.tint), Alignment.Center) { Icon(kind.icon, null, Modifier.size(18.dp), tint = Color.White) }
                        Column { Body(kind.name, weight = FontWeight.SemiBold); Small(Site.ago(post.ts)) }
                    }
                    if (post.text.isNotEmpty()) Body(post.text)
                    if (post.photo.isNotEmpty()) AsyncImage(Site.photo(post.photo), null, Modifier.fillMaxWidth().heightIn(max = 320.dp).clip(RoundedCornerShape(10.dp)), contentScale = ContentScale.FillWidth)
                    if (link.isNotEmpty()) WideButton("Read more", Icons.AutoMirrored.Filled.OpenInNew, strong = false) { context.openWeb(link) }
                }
            }
        }
    }
}

// Every camera near town at full width. The pictures refresh every two minutes.
@Composable
fun CamsScreen(cams: List<Cam>, close: () -> Unit) {
    val now by produceState(System.currentTimeMillis()) { while (true) { delay(120_000); value = System.currentTimeMillis() } }
    OverScreen("Traffic cameras", close, scroll = false) {
        LazyColumn(contentPadding = PaddingValues(16.dp, 4.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
            items(cams) { cam ->
                Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    AsyncImage(cam.fresh(now), cam.label, Modifier.fillMaxWidth().heightIn(min = 160.dp).clip(RoundedCornerShape(10.dp)).background(Look.soft), contentScale = ContentScale.FillWidth)
                    Text(cam.label, fontSize = 17.sp, fontWeight = FontWeight.SemiBold)
                }
            }
            item { Small("Live pictures from ADOT AZ511.") }
        }
    }
}

// ---- Arriving late ----

@Composable
fun LateButton() {
    Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Look.late).clickable(role = Role.Button) { App.sheet = Sheet.Late }.padding(12.dp), Arrangement.spacedBy(14.dp), Alignment.CenterVertically) {
        Box(Modifier.size(46.dp).clip(RoundedCornerShape(12.dp)).background(Color(0xFF0F1A3B)), Alignment.Center) { Icon(Icons.Filled.NightsStay, null, tint = Color(0xFFFFD67A)) }
        Column { Text("Arriving late?", color = Color.White, fontSize = 17.sp, fontWeight = FontWeight.Bold); Small("Where to go tonight, and what is open all night", color = Color(0xE6FFFFFF)) }
    }
}

@Composable
fun LateScreen(close: () -> Unit) {
    val context = LocalContext.current
    val guide = App.guide
    val late = guide?.late
    // "RV parks" or "Motels" opens that page of the guide; nothing to find means the emergency page, where the GPS card is.
    fun find(name: String) {
        close()
        App.tab = "guide"
        val page = guide?.pages?.flatMap { it.items }?.firstOrNull { it.title.lowercase().startsWith(name.lowercase()) }
        if (name.isEmpty()) App.page("emergency") else if (page != null) App.page(page.id) else { App.path.clear(); App.search = name }
    }
    OverScreen("Arriving late", close) {
        if (late == null) { Waiting(App.failed, "The guide did not load."); return@OverScreen }
        LateArt()
        Text(late.title, fontSize = 25.sp, lineHeight = 30.sp, fontWeight = FontWeight.ExtraBold)
        Body(late.lead, weight = FontWeight.SemiBold)
        val today = DayBook.today(); val dusk = DesertSky.dusk(today); val lit = DesertSky.moon().first
        val low = guide.weather?.let { w -> w.lo.getOrNull(w.months.indexOf(DesertSky.month(today))) }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) { Fact(Icons.Filled.WbTwilight, "Sunset today", DesertSky.clock(dusk.first)); Fact(Icons.Filled.Bedtime, "Dark by", DesertSky.clock(dusk.second)) }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            Fact(Icons.Filled.Brightness3, "Moon tonight", if (lit < 8) "Almost none" else if (lit > 92) "Full" else "$lit% lit")
            if (low != null) Fact(Icons.Filled.Thermostat, "Usual low in " + DesertSky.month(today), "${low.toInt()}°F") else Spacer(Modifier.weight(1f))
        }
        for ((head, places) in listOf("Where to go tonight" to late.spots, "Open all night" to late.open)) {
            Heading(head, Modifier.padding(top = 6.dp))
            for (p in places) {
                val tint = if (p.kind == "ok") Color(0xFF1F7A38) else if (p.kind == "info") Look.primary else Look.quiet
                Column(Modifier.fillMaxWidth().card(14.dp).padding(14.dp), Arrangement.spacedBy(8.dp)) {
                    Text(p.tag, Modifier.clip(RoundedCornerShape(7.dp)).background(tint.copy(alpha = 0.12f)).padding(8.dp, 4.dp), color = tint, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                    Text(p.name, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                    Body(p.text)
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        if (p.map.isNotEmpty()) WideButton("Directions", Icons.Filled.Directions, Modifier.weight(1f)) { context.directions(p.map) }
                        if (p.tel.isNotEmpty()) WideButton("Call", Icons.Filled.Call, Modifier.weight(1f), strong = false) { context.dial(p.tel) }
                        p.find.forEachIndexed { i, name -> WideButton(name, null, Modifier.weight(1f), strong = i == 0) { find(name) } }
                    }
                }
            }
        }
        for ((head, steps) in listOf("Tonight" to late.tonight, "In the morning" to late.morning)) Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(Look.soft).padding(14.dp), Arrangement.spacedBy(12.dp)) {
            Heading(head)
            steps.forEachIndexed { i, step ->
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    Box(Modifier.size(26.dp).clip(CircleShape).background(Look.primary), Alignment.Center) { Text("${i + 1}", color = Color.White, fontSize = 14.sp, fontWeight = FontWeight.Bold) }
                    Text(buildAnnotatedString { withStyle(SpanStyle(fontWeight = FontWeight.Bold)) { append(step.head) }; append(" " + step.text) }, fontSize = 15.sp, lineHeight = 21.sp)
                }
            }
        }
        WideButton("Am I on BLM land?", Icons.Filled.MyLocation) { App.land() }
        WideButton("My GPS spot and emergency numbers", Icons.Filled.MedicalServices, tint = Look.accent) { find("") }
    }
}

@Composable
private fun RowScope.Fact(icon: ImageVector, name: String, value: String) {
    Row(Modifier.weight(1f).card(12.dp).padding(10.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
        Icon(icon, null, tint = Look.primary)
        Column { Text(name, fontSize = 12.sp, color = Look.quiet, maxLines = 1); Text(value, fontSize = 15.sp, fontWeight = FontWeight.Bold, maxLines = 1) }
    }
}

// ---- Free camping against the permit area ----

private val compareRows = listOf(
    Triple("Cost", "Free", "$40 for 14 days, or $180 for the season"),
    Triple("How long", "14 days in any 28", "All season, Sept 15 to April 15"),
    Triple("Dump station", "No", "Yes, at La Posa South"),
    Triple("Water fill", "No", "Yes"),
    Triple("Trash", "No, carry it out", "Yes, dumpsters"),
    Triple("Restrooms", "No", "Yes"),
    Triple("Checking in", "A free date card from the camp host", "Buy the permit at the entrance. After hours, find a spot and register in the morning"),
    Triple("Where", "Plomosa Road, Hi Jolly, Dome Rock, Scaddan Wash, Road Runner", "La Posa North, South, West and Tyson Wash"))

@Composable
fun CompareScreen(close: () -> Unit) = OverScreen("Free camping or the permit area?", close) {
    Body("Both are on BLM land, the public land run by the Bureau of Land Management. The difference is what you get.")
    Column(Modifier.fillMaxWidth().card()) {
        Row(Modifier.fillMaxWidth().background(Look.soft).padding(14.dp, 10.dp), Arrangement.spacedBy(14.dp)) {
            Small("Free 14-day areas", Modifier.weight(1f), Look.accent, FontWeight.Bold); Small("La Posa permit area", Modifier.weight(1f), Look.primary, FontWeight.Bold)
        }
        for ((name, free, paid) in compareRows) Column(Modifier.padding(14.dp, 10.dp), Arrangement.spacedBy(3.dp)) {
            Small(name, weight = FontWeight.Bold)
            Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) { Body(free, Modifier.weight(1f)); Body(paid, Modifier.weight(1f)) }
        }
    }
    WideButton("Am I on BLM land?", Icons.Filled.MyLocation) { App.land() }
    Small("Prices and rules are the BLM's and can change. Away from these areas, most BLM land also allows free camping for 14 days unless it is posted closed.")
}

// ---- A correction, a closed business or a missing place, sent to the owner without an account ----

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun SuggestScreen(close: () -> Unit) {
    var kind by remember { mutableStateOf("change") }
    var listing by remember { mutableStateOf("") }
    var details by remember { mutableStateOf("") }
    var sending by remember { mutableStateOf(false) }
    var tried by remember { mutableStateOf(false) }
    var problem by remember { mutableStateOf("") }
    var sent by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    OverScreen("Suggest a fix", close) {
        if (sent) {
            Body("Thanks. It will be checked, and the guide updated if it holds up.")
            WideButton("Done", Icons.Filled.Check, onClick = close)
            return@OverScreen
        }
        Small("What is it?", weight = FontWeight.SemiBold)
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            for ((id, name) in listOf("change" to "Something is wrong", "add" to "A place is missing", "remove" to "A place has closed")) Chip(name, kind == id) { kind = id }
        }
        TypeBox("Name of the place", listing, { listing = it }, wrong = tried && listing.isBlank())
        TypeBox("What should it say", details, { details = it }, lines = 5, wrong = tried && details.isBlank())
        if (problem.isNotEmpty()) Body(problem, color = Look.accent, weight = FontWeight.SemiBold)
        WideButton(if (sending) "Sending…" else "Send", Icons.AutoMirrored.Filled.Send, enabled = !sending) {
            tried = true; problem = ""
            if (listing.isBlank() || details.isBlank()) problem = "Name the place and say what should change."
            else scope.launch {
                sending = true
                runCatching { Site.suggest(kind, listing.trim(), details.trim()) }.onSuccess { sent = true }.onFailure { problem = (it as? SiteError)?.message ?: "That did not send. Check your signal and try again." }
                sending = false
            }
        }
    }
}

// ---- About ----

@Composable
fun AboutScreen(close: () -> Unit) {
    val context = LocalContext.current
    @Composable fun Part(title: String, content: @Composable ColumnScope.() -> Unit) = Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) { Heading(title); content() }
    OverScreen("About", close) {
        Body("Quartzsite Campfire is a free guide, map, off-road tracker and question board for campers around Quartzsite, Arizona. It is run by one person.")
        Part("Rules for posting") {
            Body("Be kind. No harassment, hate, sexual content, scams or illegal items.")
            Body("Every post is checked by an automated service.")
            Body("See something that should not be here? Tap Report on it. It is hidden on your phone at once, reviewed, and removed within 24 hours if it breaks the rules. People who post it can be blocked.")
        }
        Part("Your privacy") {
            Body("Your email is never shown, sold or shared. Your location is used on this phone only. Asking whose land you are on far from town, or tapping a spot this app has no boundary for, sends that spot to the BLM's public map. No advertising and no tracking.")
            WideButton("Privacy policy", strong = false) { context.openWeb(Site.BASE + "/privacy") }
            WideButton("Terms of use", strong = false) { context.openWeb(Site.BASE + "/terms") }
        }
        Part("Other towns") {
            Body("Wintering in Yuma or Lake Havasu? Their guides are on the web.")
            WideButton("Yuma Foothills Campfire", Icons.AutoMirrored.Filled.OpenInNew, strong = false) { context.openWeb("https://foothillscampfire.com") }
            WideButton("Lake Havasu Campfire", Icons.AutoMirrored.Filled.OpenInNew, strong = false) { context.openWeb("https://havasucampfire.com") }
        }
        Part("Help") {
            WideButton("Help and contact", strong = false) { context.openWeb(Site.BASE + "/support") }
            WideButton("Email info@qcampfire.com", Icons.Filled.Email, strong = false) { context.openAny("mailto:info@qcampfire.com") }
        }
        Small("Maps: OpenFreeMap, © OpenMapTiles, data from OpenStreetMap. Satellite: Esri and its data providers. Land: BLM and Arizona State Land Department.")
        Small("Version ${BuildConfig.VERSION_NAME} (${BuildConfig.VERSION_CODE})")
    }
}

// ---- One position from the phone, asking for permission the first time ----

const val noLocation = "Your phone did not share its location. Turn on location, and allow it for Campfire in Settings, then tap again."

fun Context.mayLocate() = listOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION).any { ContextCompat.checkSelfPermission(this, it) == PackageManager.PERMISSION_GRANTED }

// Returns the function that asks. The answer comes back once: a position, or null when the phone will not say.
@Composable
fun rememberLocator(answer: (Location?) -> Unit): () -> Unit {
    val context = LocalContext.current
    val tell by rememberUpdatedState(answer)
    val ask = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { given -> if (given.values.any { it }) oneFix(context) { tell(it) } else tell(null) }
    return { if (context.mayLocate()) oneFix(context) { tell(it) } else ask.launch(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)) }
}

@SuppressLint("MissingPermission")
private fun oneFix(context: Context, answer: (Location?) -> Unit) {
    val manager = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    val main = Handler(Looper.getMainLooper())
    var done = false
    fun finish(at: Location?) { if (!done) { done = true; answer(at) } }
    fun last() = manager.allProviders.mapNotNull { runCatching { manager.getLastKnownLocation(it) }.getOrNull() }.filter { System.currentTimeMillis() - it.time < 120_000 }.minByOrNull { it.accuracy }
    val providers = runCatching { manager.getProviders(true) }.getOrDefault(emptyList()).filter { it != LocationManager.PASSIVE_PROVIDER }
    if (providers.isEmpty()) return finish(null)
    var left = providers.size
    var best: Location? = null
    for (p in providers) runCatching {
        LocationManagerCompat.getCurrentLocation(manager, p, null as android.os.CancellationSignal?, ContextCompat.getMainExecutor(context)) { at ->
            left--
            if (at != null && (best == null || at.accuracy < best!!.accuracy)) best = at
            if (best != null && best!!.accuracy <= 30 || left == 0) finish(best ?: last())
        }
    }.onFailure { left--; if (left == 0) finish(last()) }
    main.postDelayed({ finish(best ?: last()) }, 15_000)      // a rough position after fifteen seconds is better than none
}
