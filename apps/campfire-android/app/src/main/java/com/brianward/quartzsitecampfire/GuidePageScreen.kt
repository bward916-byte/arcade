package com.brianward.quartzsitecampfire

import android.annotation.SuppressLint
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.location.Location
import android.view.MotionEvent
import android.webkit.WebView
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import coil.compose.AsyncImage
import kotlinx.coroutines.launch
import java.time.Instant
import java.time.format.DateTimeFormatter
import java.util.Locale
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.math.roundToInt
import kotlin.math.sin

// A page of the guide: its scene, filters, map and cards, and the rest of its group at the bottom.
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun GuidePageScreen(id: String) {
    val context = LocalContext.current
    val guide = App.guide ?: return Waiting(App.failed, "The guide did not load.")
    val page = guide.page(id) ?: return
    val group = guide.group(id)!!
    val tint = Look.hex(group.color)
    val all = remember(guide, id) {
        var n = 0
        guide.lists.filter { it.id in page.lists }.flatMap { l -> l.cards.mapIndexed { i, c -> val at = guide.spots[c.title]; PlaceItem(l, i, c, at, if (at == null) null else ++n) } }
    }
    val filters = remember(all) { page.filters.filter { f -> all.any { f.fits(it.words) } } }
    var picked by remember { mutableStateOf<PageFilter?>(null) }
    val shown = remember(all, picked) { picked?.let { f -> all.filter { f.fits(it.words) } } ?: all }
    val mapped = shown.filter { it.at != null }
    var mapOpen by remember(App.demo) { mutableStateOf(App.demo.endsWith(".map")) }
    var lit by remember { mutableStateOf("") }
    val list = rememberSaveableList("page-$id")
    val scope = rememberCoroutineScope()
    val folded = id == "faq" || id == "canada"

    Column(Modifier.fillMaxSize()) {
        Row(Modifier.fillMaxWidth().padding(10.dp, 6.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
            RoundButton(Icons.AutoMirrored.Filled.ArrowBack, "Back") { App.path.removeLastOrNull2() }
            Text(page.title, Modifier.weight(1f).semantics { heading() }, fontSize = 20.sp, fontWeight = FontWeight.Bold, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        Pull({ refreshGuide(context) }) {
            LazyColumn(Modifier.fillMaxSize(), list, PaddingValues(16.dp, 2.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                if (page.art) item(key = "scene") { PageScene(id) }
                if (id == "arrive" && guide.late != null) item(key = "late") { LateButton() }
                if (id == "camping") item(key = "land") { LandAskButton() }
                if (id == "music") item(key = "cal") { WideButton("Dates and bands on the calendar", Icons.Filled.CalendarMonth) { App.calendar() } }
                if (id == "emergency") item(key = "gps") { GpsCard(guide.pins) }
                if (id == "weather" && guide.weather != null) item(key = "weather") { WeatherCard(guide.weather) }
                if (id == "photos") item(key = "photos") {
                    Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) {
                        Body("Campers' photos from around Quartzsite are on the website for now.")
                        WideButton("See the photos", Icons.Filled.PhotoLibrary) { context.openWeb(Site.BASE + "/#guide") }
                    }
                }
                if (id == "camping") {
                    item(key = "areamap") { AreaMapCard(guide) }
                    item(key = "areas") { Heading("Camping areas", Modifier.padding(top = 6.dp)) }
                    items(guide.areas, key = { "a:" + it.id }) { a -> Fold(a.name) { Text(linked(a.text), fontSize = 15.sp, lineHeight = 21.sp); PhotoBox(a.photo) } }
                }
                if (!folded && filters.isNotEmpty()) item(key = "filters") {
                    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Chip("All ${all.size}", picked == null) { picked = null }
                        for (f in filters) Chip(f.name, picked == f) { picked = f }
                    }
                }
                if (!folded && all.isNotEmpty() && (page.noun.isNotEmpty() || all.any { it.at != null })) item(key = "count") {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(page.count(shown.size), Modifier.weight(1f), fontSize = 17.sp, fontWeight = FontWeight.Bold)
                        if (mapped.isNotEmpty()) WideButton(if (mapOpen) "Hide map" else "Show on map", Icons.Filled.Map, Modifier.width(180.dp), strong = false) { mapOpen = !mapOpen }
                    }
                }
                if (mapOpen && mapped.isNotEmpty()) item(key = "map") {
                    PageMap(mapped, tint) { item ->
                        lit = item.id
                        scope.launch {
                            val before = list.layoutInfo.totalItemsCount - shown.size - 1 - (if (page.note.isNotEmpty()) 1 else 0) - guide.lists.count { it.id in page.lists && it.note.isNotEmpty() } - 1
                            list.animateScrollToItem((before + shown.indexOf(item)).coerceAtLeast(0))
                        }
                    }
                }
                if (folded) items(all, key = { it.id }) { Fold(it.card.title) { Text(linked(it.card.text), fontSize = 15.sp, lineHeight = 21.sp) } }
                else items(shown, key = { it.id }) { item ->
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        if (page.lists.size > 1 && shown.first { it.list.id == item.list.id }.id == item.id) Heading(item.list.label, Modifier.padding(top = 8.dp))
                        PlaceCard(item, guide, tint, lit == item.id)
                    }
                }
                items((listOf(page.note) + guide.lists.filter { it.id in page.lists }.map { it.note }).filter { it.isNotEmpty() }) { Small(it) }
                item(key = "suggest") { SuggestRow() }
                item(key = "more") {
                    Column(Modifier.padding(top = 10.dp), Arrangement.spacedBy(8.dp)) {
                        Heading("More in " + group.name.lowercase())
                        Tiles(group.items.filter { it.id != id }, guide)
                    }
                }
            }
        }
    }
}

// SnapshotStateList.removeLast clashes with a newer Java method on older phones, so the last one is taken off by its place.
fun <T> MutableList<T>.removeLastOrNull2() { if (isNotEmpty()) removeAt(lastIndex) }

// A title that opens to show the rest.
@Composable
fun Fold(title: String, content: @Composable ColumnScope.() -> Unit) {
    var open by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxWidth().card(14.dp)) {
        Row(Modifier.fillMaxWidth().clickable(role = Role.Button) { open = !open }.padding(14.dp, 13.dp), verticalAlignment = Alignment.CenterVertically) {
            Text(title, Modifier.weight(1f), fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
            Icon(if (open) Icons.Filled.ExpandLess else Icons.Filled.ExpandMore, if (open) "Close" else "Open", tint = Look.primary)
        }
        AnimatedVisibility(open) { Column(Modifier.padding(14.dp, 0.dp, 14.dp, 14.dp), Arrangement.spacedBy(10.dp), content = content) }
    }
}

@Composable
fun PhotoBox(photo: Photo?) {
    if (photo == null) return
    val context = LocalContext.current
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        AsyncImage(photo.url, null, Modifier.fillMaxWidth().height(180.dp).clip(RoundedCornerShape(10.dp)).background(Color(0x22888888)), contentScale = ContentScale.Crop)
        if (photo.credit.isNotEmpty()) Small(photo.credit, Modifier.clickable(enabled = photo.page.startsWith("http")) { context.openWeb(photo.page) })
    }
}

private class Act(val title: String, val icon: ImageVector, val strong: Boolean, val go: () -> Unit)

// A place, rule or sight as a card: what it is, where it is, its menu, and buttons to call it or drive there.
@Composable
fun PlaceCard(item: PlaceItem, guide: Guide, tint: Color, lit: Boolean = false) {
    val context = LocalContext.current
    val card = item.card
    val parts = remember(card.text) { PlaceParts(card.text) }
    var menuOpen by remember { mutableStateOf(App.demo == "search") }
    val acts = remember(item) {
        val out = ArrayList<Act>()
        if (card.title == "In an emergency" || card.title == "Emergencies") out.add(Act("Call 911", Icons.Filled.Call, true) { context.dial("911") }) else {
            for (phone in parts.phones.take(3)) out.add(Act(if (parts.phones.size > 1) phone else "Call", Icons.Filled.Call, true) { context.dial(phone) })
            if (item.at != null) out.add(Act("Directions", Icons.Filled.Directions, false) { context.directions("${item.at.first},${item.at.second}") })
            else if (card.map.isNotEmpty()) out.add(Act("Directions", Icons.Filled.Directions, false) { context.openAny(card.map.replace("/search/?api=1&query=", "/dir/?api=1&destination=")) })
            for (site in parts.sites.take(3)) out.add(Act(if (parts.sites.size > 1) site.substringBefore('/') else "Website", Icons.Filled.Language, false) { context.openWeb("https://$site") })
            if (out.isEmpty() && card.title in guide.lookup) out.add(Act("Find in Maps", Icons.Filled.Place, false) { context.openAny("https://www.google.com/maps/search/?api=1&query=" + android.net.Uri.encode(card.title + " Quartzsite AZ")) })
        }
        out
    }
    Column(Modifier.fillMaxWidth().card(edge = if (lit) tint else Look.line, width = if (lit) 3.dp else 1.dp).padding(13.dp), Arrangement.spacedBy(10.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            if (item.number != null) Box(Modifier.size(28.dp).clip(CircleShape).background(tint), Alignment.Center) { Text(item.number.toString(), color = Color.White, fontSize = 13.sp, fontWeight = FontWeight.Bold) }
            Column(Modifier.weight(1f), Arrangement.spacedBy(4.dp)) {
                Text(card.title, Modifier.semantics { heading() }, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                guide.tags[card.title]?.let { Text(it, Modifier.clip(CircleShape).background(Look.gold.copy(alpha = 0.35f)).padding(8.dp, 3.dp), color = Color(0xFF7A3D00), fontSize = 12.sp, fontWeight = FontWeight.Bold) }
                guide.confirmed[card.title]?.let { Small("Confirmed by the owner, " + Instant.ofEpochMilli(it).atZone(townZone).format(DateTimeFormatter.ofPattern("MMMM yyyy", Locale.US)), color = Look.primary, weight = FontWeight.Bold) }
                if (parts.rest.isNotEmpty()) SelectionContainer { Text(linked(parts.rest), fontSize = 15.sp, lineHeight = 21.sp) }
                if (parts.address.isNotEmpty()) Body(parts.address, color = Look.quiet)
            }
        }
        PhotoBox(card.photo)
        card.menu?.let { menu ->
            Row(Modifier.fillMaxWidth().heightIn(min = 44.dp).clip(RoundedCornerShape(11.dp)).background(Look.accent.copy(alpha = 0.14f)).clickable(role = Role.Button) { menuOpen = !menuOpen }.padding(horizontal = 13.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
                Icon(Icons.Filled.Restaurant, null, Modifier.size(18.dp), tint = Look.accent)
                Text(if (menu.priced) "Menu, " + menu.range else "What they serve", Modifier.weight(1f), color = Look.accent, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                Icon(if (menuOpen) Icons.Filled.ExpandLess else Icons.Filled.ExpandMore, null, tint = Look.accent)
            }
            AnimatedVisibility(menuOpen) { MenuBox(menu) }
        }
        for (row in acts.chunked(2)) Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { for (a in row) WideButton(a.title, a.icon, Modifier.weight(1f), a.strong, onClick = a.go) }
    }
}

// The menu inside an opened place: dishes by kind, prices lined up on the right.
@Composable
private fun MenuBox(menu: PlaceMenu) {
    val context = LocalContext.current
    Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(Look.soft.copy(alpha = 0.6f)).padding(12.dp), Arrangement.spacedBy(12.dp)) {
        for (g in menu.groups) Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Text(g.name, color = Look.accent, fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
            if (g.items.any { it.price != null }) for (i in g.items) Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Body(i.name, Modifier.weight(1f))
                i.price?.let { Body(PlaceMenu.money(it), weight = FontWeight.SemiBold) }
            } else Body(g.items.joinToString("  \u00B7  ") { it.name })
        }
        Small("From ${menu.from}, read ${menu.day}. " + if (menu.priced) "Prices change, so check before you order." else "Dishes change, so ask when you get there.")
        if (menu.url.startsWith("http")) WideButton(menu.button.ifEmpty { "Full menu" }, Icons.Filled.Language) { context.openWeb(menu.url) }
    }
}

// The moving drawing at the top of a page: the website's own, packed in the app, so it plays with no signal.
private class Scene(context: Context) : WebView(context) {
    override fun dispatchTouchEvent(event: MotionEvent) = false      // a finger on it scrolls the page
}
@SuppressLint("SetJavaScriptEnabled")
@Composable
private fun PageScene(id: String) {
    AndroidView({ context ->
        Scene(context).apply {
            settings.javaScriptEnabled = true
            isVerticalScrollBarEnabled = false; isHorizontalScrollBarEnabled = false
            setBackgroundColor(android.graphics.Color.TRANSPARENT)
            val art = runCatching { context.assets.open("page-art.txt").bufferedReader().use { it.readText() } }.getOrDefault("")
            val key = id.filter { it.isLetter() }
            val css = "html,body{margin:0;background:transparent;overflow:hidden}.pgart{border:0!important;border-radius:0!important}.pgart svg{height:112px!important}"
            loadDataWithBaseURL("https://app.local/", "<!doctype html><html><head><meta name=viewport content='width=device-width,initial-scale=1'></head><body><div id=s class='pgart on'></div>" +
                "<script>window.PAGE_ART_TOWN='quartzsite';</script><script>$art</script><script>var b=document.getElementById('s'),s=document.createElement('style');s.textContent=pageArt.css+\"$css\";document.head.appendChild(s);var f=pageArt.art['$key'];if(f)b.innerHTML=f();</script></body></html>",
                "text/html", "utf-8", null)
        }
    }, Modifier.fillMaxWidth().height(112.dp).clip(RoundedCornerShape(16.dp)), onRelease = { it.destroy() })
}

@Composable
fun LandAskButton() {
    Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Brush.linearGradient(listOf(Look.primary, Color(0xFF0B4F4B)))).clickable(role = Role.Button) { App.land() }.padding(10.dp), Arrangement.spacedBy(14.dp), Alignment.CenterVertically) {
        LandArt()
        Column(Modifier.weight(1f)) {
            Text("Am I on BLM land?", color = Color.White, fontSize = 19.sp, fontWeight = FontWeight.Bold)
            Text("Opens the map and shows whose land you are on", color = Color(0xE6FFFFFF), fontSize = 12.sp, lineHeight = 15.sp, fontWeight = FontWeight.SemiBold)
        }
    }
}

// What the weather is like, month by month.
@Composable
private fun WeatherCard(weather: Weather) {
    val warm = Color(0xFFC2571A); val cool = Color(0xFF2E709E)
    val measure = rememberTextMeasurer()
    val n = minOf(weather.months.size, weather.hi.size, weather.lo.size)
    Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) {
        Heading("What the weather is like")
        if (n > 1) Canvas(Modifier.fillMaxWidth().height(230.dp).semantics { contentDescription = "Average high and low temperature for each month" }) {
            val foot = 20.dp.toPx(); val step = size.width / n
            fun x(i: Int) = step * (i + 0.5f)
            fun y(v: Double) = ((size.height - foot) * (1 - (v - 30) / 95)).toFloat()
            fun line(v: List<Double>) = Path().apply { for (i in 0 until n) if (i == 0) moveTo(x(i), y(v[i])) else lineTo(x(i), y(v[i])) }
            drawPath(line(weather.hi).apply { for (i in n - 1 downTo 0) lineTo(x(i), y(weather.lo[i])); close() }, warm.copy(alpha = 0.12f))
            for ((v, c, up) in listOf(Triple(weather.hi, warm, true), Triple(weather.lo, cool, false))) {
                drawPath(line(v), c, style = Stroke(2.dp.toPx(), join = StrokeJoin.Round))
                for (i in 0 until n) {
                    drawCircle(c, 3.5.dp.toPx(), Offset(x(i), y(v[i])))
                    val t = measure.measure(v[i].roundToInt().toString(), TextStyle(fontSize = 11.sp, fontWeight = FontWeight.Bold, color = Look.ink))
                    drawText(t, topLeft = Offset(x(i) - t.size.width / 2f, if (up) y(v[i]) - t.size.height - 5.dp.toPx() else y(v[i]) + 5.dp.toPx()))
                }
            }
            for (i in 0 until n) { val t = measure.measure(weather.months[i], TextStyle(fontSize = 10.5.sp, color = Look.quiet)); drawText(t, topLeft = Offset(x(i) - t.size.width / 2f, size.height - t.size.height)) }
        }
        Small("Orange is the average afternoon high and blue the average overnight low, in °F. The camping season is November to March.")
        for (l in weather.lines) if (l.size > 1) Text(buildAnnotatedString { withStyle(SpanStyle(fontWeight = FontWeight.Bold)) { append(l[0] + ": ") }; append(l[1]) }, fontSize = 15.sp, lineHeight = 21.sp)
        Small(weather.note)
    }
}

// "My GPS coordinates" for an emergency. The position is worked out on the phone and is never sent to the site.
@Composable
private fun GpsCard(pins: List<Pin>) {
    val context = LocalContext.current
    var place by remember { mutableStateOf<Location?>(null) }
    var busy by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var copied by remember { mutableStateOf(false) }
    val find = rememberLocator { found -> busy = false; if (found != null) place = found else note = noLocation }

    // "About 2.1 miles west of Dome Rock", from the nearest camping pin or sight.
    fun near(p: Location): String {
        val b = pins.filter { it.kind == "ltva" || it.kind == "free" || it.kind == "see" }.minByOrNull { hypot((p.longitude - it.lon) * 57.6, (p.latitude - it.lat) * 69) } ?: return ""
        val dx = (p.longitude - b.lon) * 57.6; val dy = (p.latitude - b.lat) * 69; val d = hypot(dx, dy)
        if (d > 60) return ""
        if (d < 0.15) return "At " + b.name
        val dir = listOf("north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest")[(((Math.toDegrees(atan2(dx, dy)) + 360) % 360) / 45).roundToInt() % 8]
        return "About " + (if (d < 10) String.format(Locale.US, "%.1f", d) else d.roundToInt().toString()) + " miles $dir of " + b.name
    }
    fun numbers(p: Location) = String.format(Locale.US, "%.5f, %.5f", p.latitude, p.longitude)
    fun feet(p: Location) = (p.accuracy * 3.28 / 10).roundToInt() * 10
    fun message(p: Location) = "My location: ${numbers(p)} (GPS, within about ${feet(p)} feet)." + near(p).let { if (it.isEmpty()) "" else " $it, near Quartzsite, Arizona." } +
        " Map: https://maps.google.com/?q=" + numbers(p).replace(" ", "")

    Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) {
        Heading("Tell them where you are")
        Body("A campsite has no address. Your phone can give your exact position, even with no signal.")
        WideButton(if (place == null) "Show my GPS coordinates" else "Update my coordinates", Icons.Filled.MyLocation, tint = Look.accent) { copied = false; busy = true; note = ""; find() }
        if (busy) Small("Finding where you are…")
        if (note.isNotEmpty()) Small(note, color = Look.accent)
        place?.let { p ->
            SelectionContainer { Text(numbers(p), fontSize = 25.sp, fontWeight = FontWeight.Bold, maxLines = 1) }
            Body("Good to within about ${feet(p)} feet." + near(p).let { if (it.isEmpty()) "" else " $it." })
            Small("Read the two numbers to the 911 dispatcher exactly as shown: latitude first, then longitude. The minus sign means west.")
            WideButton("Call 911", Icons.Filled.Call, tint = Look.accent) { context.dial("911") }
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                WideButton("Share", Icons.Filled.Share, Modifier.weight(1f), strong = false) { context.share(message(p)) }
                WideButton(if (copied) "Copied" else "Copy", Icons.Filled.ContentCopy, Modifier.weight(1f), strong = false) {
                    (context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager).setPrimaryClip(ClipData.newPlainText("My location", message(p))); copied = true
                }
            }
        }
    }
}

// Where each camping area sits on the sketch, on a 360 by 400 sheet, and which side its name goes on.
private class Spot(val x: Float, val y: Float, val side: Int, val drop: Float = 0f)
private val areaSpots = mapOf("plomosa" to Spot(238f, 66f, 1), "hijolly" to Spot(200f, 98f, 1), "domerock" to Spot(58f, 176f, 0, 26f), "scaddan" to Spot(300f, 178f, 0, -18f), "lpnorth" to Spot(206f, 214f, 1),
    "lpwest" to Spot(154f, 232f, -1), "lptyson" to Spot(154f, 286f, -1), "lpsouth" to Spot(206f, 268f, 1), "roadrunner" to Spot(154f, 356f, -1))

// The hand-drawn map of the camping areas, the two highways and Tyson Wash. Tap an area to read about it.
@Composable
private fun AreaMapCard(guide: Guide) {
    val context = LocalContext.current
    var selected by remember { mutableStateOf(if (App.demo == "camping") "lpsouth" else "") }
    val t by sceneTime()
    val measure = rememberTextMeasurer()
    val ink = Color(0xFF403329); val clay = Color(0xFFC2421A); val blue = Color(0xFF3880B8); val road = Color(0xFF5C5761)
    Column(Modifier.fillMaxWidth().card(), Arrangement.spacedBy(10.dp)) {
        Canvas(Modifier.fillMaxWidth().aspectRatio(0.9f).semantics { contentDescription = "Sketch map of the camping areas around Quartzsite" }.pointerInput(guide) {
            detectTapGestures { at ->
                val s = size.width / 360f
                val best = guide.areas.mapNotNull { a -> areaSpots[a.id]?.let { a.id to hypot(at.x - it.x * s, at.y - it.y * s) } }.minByOrNull { it.second }
                if (best != null && best.second < 34 * s) selected = if (selected == best.first) "" else best.first
            }
        }) {
            val s = size.width / 360f
            fun pt(x: Float, y: Float) = Offset(x * s, y * s)
            fun lines(vararg sets: List<Pair<Float, Float>>) = Path().apply { for (l in sets) l.forEachIndexed { i, q -> if (i == 0) moveTo(q.first * s, q.second * s) else lineTo(q.first * s, q.second * s) } }
            fun round(w: Float, dash: PathEffect? = null) = Stroke(w * s, cap = StrokeCap.Round, join = StrokeJoin.Round, pathEffect = dash)
            fun label(words: String, x: Float, y: Float, side: Int, px: Float, color: Color, weight: FontWeight = FontWeight.Normal) {
                val m = measure.measure(words, TextStyle(fontSize = (px * s).toSp(), fontWeight = weight, color = color))
                drawText(m, topLeft = Offset(x * s - (if (side > 0) 0f else if (side < 0) m.size.width.toFloat() else m.size.width / 2f), y * s - m.size.height / 2f))
            }
            drawRect(Brush.verticalGradient(listOf(Color(0xFFF7E6C2), Color(0xFFE8C99E))))
            for ((x, y, rings) in listOf(Triple(52f, 196f, listOf(46f to 30f, 30f to 18f, 14f to 8f)), Triple(292f, 82f, listOf(52f to 30f, 34f to 18f, 16f to 8f)), Triple(300f, 320f, listOf(48f to 40f, 28f to 22f))))
                for ((rx, ry) in rings) drawOval(ink.copy(alpha = 0.18f), pt(x - rx, y - ry), Size(rx * 2 * s, ry * 2 * s), style = Stroke(1.dp.toPx()))
            for ((x, y) in listOf(40f to 232f, 300f to 70f, 296f to 312f, 322f to 330f)) drawPath(lines(listOf(x - 14 to y, x - 6 to y - 11, x - 1 to y - 5, x + 4 to y - 14, x + 14 to y)), ink.copy(alpha = 0.45f), style = round(1.6f))
            for ((x, y) in listOf(96f to 92f, 110f to 60f, 318f to 270f, 60f to 300f, 326f to 232f, 270f to 382f))
                drawPath(lines(listOf(x to y, x to y - 16), listOf(x to y - 7, x - 5 to y - 7, x - 5 to y - 12), listOf(x to y - 10, x + 5 to y - 10, x + 5 to y - 14)), Color(0xBF5C7A4D), style = round(1.8f))
            val wash = Path().apply { moveTo(128 * s, 400 * s); cubicTo(136 * s, 350 * s, 122 * s, 318 * s, 130 * s, 286 * s); cubicTo(138 * s, 254 * s, 158 * s, 214 * s, 162 * s, 180 * s); cubicTo(166 * s, 146 * s, 152 * s, 110 * s, 146 * s, 70 * s); cubicTo(140 * s, 30 * s, 138 * s, 30 * s, 134 * s, 0f) }
            drawPath(wash, blue.copy(alpha = 0.25f), style = round(7f))
            drawPath(wash, blue, style = round(3f, PathEffect.dashPathEffect(floatArrayOf(9 * s, 7 * s), (t * 14 * s % (16 * s)).toFloat())))
            label("Tyson Wash", 52f, 332f, 1, 11f, blue, FontWeight.SemiBold)
            val roads = lines(listOf(0f to 150f, 360f to 150f), listOf(180f to 0f, 180f to 400f))
            drawPath(roads, road, style = Stroke(7 * s))
            drawPath(roads, Color.White, style = Stroke(1.2f * s, pathEffect = PathEffect.dashPathEffect(floatArrayOf(6 * s, 6 * s))))
            drawPath(lines(listOf(180f to 42f, 330f to 42f)), road.copy(alpha = 0.7f), style = Stroke(3 * s))
            for ((words, x, y, side) in listOf(Lab("I-10 west to Blythe", 14f, 136f, 1), Lab("east to Phoenix", 346f, 136f, -1), Lab("Hwy 95 to Parker", 190f, 18f, 1), Lab("Hwy 95 to Yuma", 170f, 388f, -1), Lab("Plomosa Rd", 326f, 32f, -1))) label(words, x, y, side, 10f, ink.copy(alpha = 0.8f))
            drawCircle(ink.copy(alpha = 0.6f), 13 * s, pt(332f, 372f), style = Stroke(1.2.dp.toPx()))
            drawPath(lines(listOf(332f to 362f, 336f to 372f, 328f to 372f)).apply { close() }, clay)
            label("N", 332f, 352f, 0, 10f, ink, FontWeight.Bold)
            drawCircle(Color(0x47FF9500), ((20 + 5 * sin(t * 2)) * s).toFloat(), pt(180f, 150f))
            drawRoundRect(clay, pt(170f, 140f), Size(20 * s, 20 * s), androidx.compose.ui.geometry.CornerRadius(4 * s))
            label("Quartzsite", 196f, 172f, 1, 12f, ink, FontWeight.Bold)
            // The camping areas: filled for a Long Term Visitor Area, open for free 14-day camping.
            for (a in guide.areas) {
                val spot = areaSpots[a.id] ?: continue
                val on = a.id == selected
                if (on) drawCircle(Color(0xB3FF9500), ((20 + 4 * sin(t * 4)) * s).toFloat(), pt(spot.x, spot.y), style = Stroke(3 * s))
                drawCircle(if (a.kind == "ltva") Look.primary else Color.White, (if (on) 14 else 12) * s, pt(spot.x, spot.y))
                drawCircle(if (on) clay else Look.primary, (if (on) 14 else 12) * s, pt(spot.x, spot.y), style = Stroke((if (on) 4f else 2.5f) * s))
                label(a.name, spot.x + spot.side * 18, spot.y + spot.drop, spot.side, 12f, ink, FontWeight.Bold)
            }
        }
        Column(Modifier.padding(14.dp, 0.dp, 14.dp, 14.dp), Arrangement.spacedBy(8.dp)) {
            Small("Open circle: free, 14 days.  Filled circle: permit area.  Blue: wash.", color = Look.primary, weight = FontWeight.SemiBold)
            val a = guide.areas.firstOrNull { it.id == selected }
            if (a == null) Body("Tap a camping area to read about it. Never camp in the wash: it floods.", color = Look.quiet) else {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(a.name, Modifier.weight(1f), fontSize = 17.sp, fontWeight = FontWeight.Bold)
                    Text(if (a.kind == "ltva") "LTVA permit" else "Free, 14 days", Modifier.clip(CircleShape).background(Look.soft).padding(9.dp, 4.dp), color = Look.primary, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                }
                Text(linked(a.text), fontSize = 15.sp, lineHeight = 21.sp)
                PhotoBox(a.photo)
                guide.pins.firstOrNull { it.area == a.id }?.let { pin -> WideButton("Directions", Icons.Filled.Directions, strong = false) { context.directions("${pin.lat},${pin.lon}") } }
            }
        }
    }
}
private data class Lab(val words: String, val x: Float, val y: Float, val side: Int)
