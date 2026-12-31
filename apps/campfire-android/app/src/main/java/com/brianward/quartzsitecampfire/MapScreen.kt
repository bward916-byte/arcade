package com.brianward.quartzsitecampfire

import android.location.Location
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.FormatListBulleted
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import java.util.Locale

// What the Map tab is showing, kept while another tab is open.
private object Looking {
    var pin by mutableStateOf<Pin?>(null)
    var answer by mutableStateOf<LandAnswer?>(null)
    var tapped by mutableStateOf(false)      // the answer is for a spot that was tapped, not for where they are
}

@Composable
fun MapScreen() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var finding by remember { mutableStateOf(false) }
    var me by remember { mutableStateOf<Location?>(null) }
    var asking by remember { mutableStateOf<Job?>(null) }
    val pins = remember(App.guide, MapKit.places) { App.guide?.pins.orEmpty().filter { groupOf(it).id in MapKit.places } }

    LaunchedEffect(Unit) { MapKit.loadLand() }
    LaunchedEffect(MapKit.routes) { if (MapKit.routes.isNotEmpty()) MapKit.loadRoutes() }
    LaunchedEffect(MapKit.extras) {
        MapKit.note = ""
        if ("mines" in MapKit.extras || "districts" in MapKit.extras) MapKit.loadMines()
        if ("wild" in MapKit.extras) MapKit.loadWild()
        if ("fire" in MapKit.extras) MapKit.loadFires()
    }

    val find = rememberLocator { at ->
        finding = false
        Looking.tapped = false
        me = at
        val land = MapKit.landMap
        when {
            at == null -> Looking.answer = LandAnswer(null, noLocation)
            land == null -> Looking.answer = LandAnswer(null, "The land boundaries have not loaded, so the map cannot say whose land it is.")
            land.beyond(at.latitude, at.longitude) -> {      // far from town: ask the national record
                Looking.answer = LandAnswer(null, "Checking whose land this is…")
                asking = scope.launch {
                    val found = LandOwner.at(at.latitude, at.longitude)
                    Looking.answer = if (found == null) LandAnswer(null, "You are outside the area saved in this app, and the owner lookup did not answer. Check your signal.")
                        else LandAnswer(found.onBlm, (if (found.onBlm == true) "Yes. " else "No. You are not on BLM land. ") + found.words)
                }
            }
            else -> Looking.answer = land.answer(at.latitude, at.longitude, at.accuracy.toDouble())
        }
    }
    fun ask() { asking?.cancel(); Looking.pin = null; Looking.answer = null; finding = true; find() }
    fun spot(lat: Double, lon: Double, ownerFirst: Boolean) {
        asking?.cancel()
        finding = false
        Looking.tapped = true
        Looking.pin = null
        val known = MapKit.landMap?.describe(lat, lon)
        if (known != null && !ownerFirst) { Looking.answer = LandAnswer(null, known); return }
        Looking.answer = LandAnswer(null, "Checking whose land this is…")
        asking = scope.launch { Looking.answer = LandAnswer(null, LandOwner.at(lat, lon)?.words ?: known ?: "Not public land as far as this map knows. It is likely private or state land.") }
    }
    LaunchedEffect(Looking.pin) { MapKit.open = Looking.pin }
    // An address or place picked on the Find screen. An address opens its parcel once the property lines there have arrived.
    LaunchedEffect(MapKit.found) {
        val hit = MapKit.found ?: return@LaunchedEffect
        asking?.cancel()
        Looking.answer = null; Parcels.picked = null; Looking.pin = hit.pin
        MapKit.focus = hit.pin ?: Pin(hit.title, hit.lat, hit.lon, "address", "", "", "", "")
        if (hit.pin == null) {
            for (i in 0 until 15) { kotlinx.coroutines.delay(400); Parcels.at(hit.lat, hit.lon)?.let { Parcels.picked = it; MapKit.found = null; return@LaunchedEffect } }
            Looking.tapped = true
            Looking.answer = LandAnswer(null, hit.title + ", " + hit.detail + ".")
        }
        MapKit.found = null
    }
    LaunchedEffect(App.askLand) { if (App.askLand > 0) { App.askLand = 0; MapKit.loadLand(); ask() } }
    LaunchedEffect(App.demo) { if (App.demo == "map.tap") { MapKit.loadLand(); spot(33.70, -114.28, false) } }

    Column(Modifier.fillMaxSize()) {
        // The question, and its answer under it.
        Row(Modifier.fillMaxWidth().padding(12.dp, 6.dp).shadow(3.dp, RoundedCornerShape(16.dp)).clip(RoundedCornerShape(16.dp)).background(Look.primary).clickable(role = Role.Button) { ask() }.padding(10.dp, 8.dp),
            Arrangement.spacedBy(14.dp, Alignment.CenterHorizontally), Alignment.CenterVertically) {
            LandArt()
            Column(Modifier.weight(1f, false)) {
                Text("Am I on BLM land?", color = Color.White, fontSize = 19.sp, fontWeight = FontWeight.Bold)
                Text("Tap to see whose land you are standing on", color = Color(0xE6FFFFFF), fontSize = 12.sp, lineHeight = 15.sp, fontWeight = FontWeight.SemiBold)
            }
        }
        val a = Looking.answer
        if (finding) Small("Finding where you are…", Modifier.padding(16.dp, 4.dp))
        else if (a != null) Row(Modifier.fillMaxWidth().height(IntrinsicSize.Min).background(if (a.onBlm == true) Look.soft else Look.card)) {
            Box(Modifier.width(5.dp).fillMaxHeight().background(if (a.onBlm == false) Look.accent else Look.primary))
            Column(Modifier.weight(1f).padding(12.dp, 10.dp), Arrangement.spacedBy(3.dp)) {
                Body(a.words, weight = FontWeight.SemiBold)
                Small(if (Looking.tapped) "The spot you tapped. Edges are approximate; signs and fences on the ground decide."
                    else "You are the blue dot. Edges are approximate; signs and fences on the ground decide. Tap anywhere on the map to check another spot.")
            }
            Box(Modifier.size(44.dp).clickable(role = Role.Button) { Looking.answer = null }, Alignment.Center) { Icon(Icons.Filled.Cancel, "Close", tint = Look.quiet) }
        } else if (!MapKit.hintSeen) Small("Yellow is BLM land. Tap the layers button on the right for trails, town limits, the reservation and more.", Modifier.padding(16.dp, 2.dp).padding(bottom = 4.dp))
        if (Parcels.on && Parcels.failed) Small("The property lines did not load. Check your signal.", Modifier.padding(16.dp, 4.dp), color = Look.accent, weight = FontWeight.SemiBold)
        if (MapKit.note.isNotEmpty()) Small(MapKit.note, Modifier.padding(16.dp, 4.dp), color = Look.accent, weight = FontWeight.SemiBold)
        else if (MapKit.routes.isNotEmpty()) Small("A line on the map does not mean a route is open, legal for your vehicle or passable.", Modifier.padding(horizontal = 16.dp).padding(bottom = 5.dp))

        Box(Modifier.weight(1f).fillMaxWidth()) {
            CampMap(MapShows("map", if (MapKit.satellite) "sat" else "street", MapKit.land, MapKit.routes, MapKit.extras, MapKit.national, Parcels.on), pins, me, onPin = { Looking.answer = null; Parcels.picked = null; Looking.pin = it }, onMine = { App.sheet = Sheet.OldMine(it) },
                onArea = { kind, name ->
                    asking?.cancel()
                    finding = false
                    Looking.tapped = true
                    Looking.pin = null
                    Looking.answer = LandAnswer(null, if (kind == "fire") (if (name.isEmpty()) "A wildfire" else "$name fire") + ", burning now. The outline can lag the fire. Follow evacuation orders and road closures, not this map."
                        else name.ifEmpty { "A BLM wilderness area" } + ". BLM wilderness: no vehicles, bikes or drones inside. Walking in and backpack camping are allowed.")
                },
                onGround = { spot(it.latitude, it.longitude, false); Parcels.picked = Parcels.at(it.latitude, it.longitude) }, onHold = { spot(it.latitude, it.longitude, true) })
            val pin = Looking.pin
            val lot = Parcels.picked
            if (lot != null) Column(Modifier.align(Alignment.BottomCenter).padding(12.dp).shadow(6.dp, RoundedCornerShape(16.dp)).fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(8.dp)) { ParcelCard(lot) { Parcels.picked = null } }
            else if (pin == null) Column(Modifier.align(Alignment.BottomEnd).padding(end = 14.dp, bottom = 34.dp), Arrangement.spacedBy(10.dp)) {
                MapButton(Icons.Filled.Search, "Find an address or place") { App.sheet = Sheet.Find }
                Box {
                    MapButton(Icons.Filled.Layers, "Map layers, ${MapKit.count} on") { MapKit.sawHint(); App.sheet = Sheet.Layers }
                    Text("${MapKit.count}", Modifier.align(Alignment.TopEnd).offset(4.dp, (-4).dp).clip(CircleShape).background(Look.accent).padding(horizontal = 6.dp, vertical = 1.dp), color = Color.White, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                }
                MapButton(if (MapKit.satellite) Icons.Filled.Map else Icons.Filled.Satellite, if (MapKit.satellite) "Show the road map" else "Show satellite") { MapKit.satellite = !MapKit.satellite }
                MapButton(Icons.AutoMirrored.Filled.FormatListBulleted, "List of places") { App.sheet = Sheet.PlaceList }
            } else Column(Modifier.align(Alignment.BottomCenter).padding(12.dp).shadow(6.dp, RoundedCornerShape(16.dp)).fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(8.dp)) {
                Row {
                    Column(Modifier.weight(1f)) { Text(pin.name, fontSize = 17.sp, fontWeight = FontWeight.Bold); Small(pin.list.ifEmpty { groupOf(pin).name }) }
                    RoundButton(Icons.Filled.Close, "Close", size = 40.dp) { Looking.pin = null }
                }
                if (pin.text.isNotEmpty()) Text(linked(pin.text), fontSize = 15.sp, lineHeight = 20.sp, maxLines = 5, overflow = TextOverflow.Ellipsis)
                WideButton("Directions", Icons.Filled.Directions) { context.directions("${pin.lat},${pin.lon}") }
            }
        }
    }
}

@Composable
private fun MapButton(icon: ImageVector, label: String, onClick: () -> Unit) = RoundButton(icon, label, Modifier.shadow(3.dp, CircleShape), 48.dp, Look.card, onClick)

// Every place now showing, by name. Tapping one moves the map there and opens it.
@Composable
fun PlaceListScreen(close: () -> Unit) {
    val pins = remember(App.guide, MapKit.places) { App.guide?.pins.orEmpty().filter { groupOf(it).id in MapKit.places }.sortedBy { it.name } }
    OverScreen("${pins.size} places shown", close, scroll = false) {
        LazyColumn(contentPadding = PaddingValues(16.dp, 4.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            items(pins) { pin ->
                Row(Modifier.fillMaxWidth().card(12.dp).clickable(role = Role.Button) { Looking.answer = null; Parcels.picked = null; Looking.pin = pin; MapKit.focus = pin; close() }.padding(12.dp, 10.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
                    GuideIcon(iconOf(pin), Color(groupOf(pin).color), 30.dp)
                    Body(pin.name, Modifier.weight(1f), weight = FontWeight.SemiBold)
                }
            }
        }
    }
}

// ---- the layer screen: one row per layer, with a line on what each one shows and where it comes from ----

private fun Set<String>.flip(id: String) = if (id in this) this - id else this + id

@Composable
private fun LayerPart(title: String, foot: String, content: @Composable ColumnScope.() -> Unit) = Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
    Heading(title, Modifier.padding(top = 6.dp))
    Column(Modifier.fillMaxWidth().card().padding(horizontal = 14.dp, vertical = 4.dp), content = content)
    if (foot.isNotEmpty()) Small(foot)
}

@Composable
private fun LayerRow(name: String, about: String, on: Boolean, flip: () -> Unit, swatch: @Composable () -> Unit) =
    Row(Modifier.fillMaxWidth().clickable(role = Role.Switch, onClick = flip).padding(vertical = 9.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
        Box(Modifier.size(28.dp).align(Alignment.Top), Alignment.Center) { swatch() }
        Column(Modifier.weight(1f)) { Text(name, fontSize = 16.sp, fontWeight = FontWeight.SemiBold); Small(about) }
        Switch(on, { flip() })
    }

@Composable
private fun Patch(color: Int, dashed: Boolean) = Canvas(Modifier.size(26.dp)) {
    val r = CornerRadius(5.dp.toPx())
    drawRoundRect(Color(color).copy(alpha = 0.4f), cornerRadius = r)
    drawRoundRect(Color(color), cornerRadius = r, style = Stroke(2.dp.toPx(), pathEffect = if (dashed) PathEffect.dashPathEffect(floatArrayOf(4.dp.toPx(), 3.dp.toPx())) else null))
}

@Composable
private fun Dash(color: Int) = Canvas(Modifier.size(28.dp, 6.dp)) {
    val m = size.height / 2
    drawLine(Color(color), Offset(m, m), Offset(size.width - m, m), size.height, StrokeCap.Round)
}

@Composable
fun LayersScreen(close: () -> Unit) = OverScreen("Map layers", close) {
    Row(Modifier.height(IntrinsicSize.Min), Arrangement.spacedBy(8.dp)) {
        Preset("Camping", Icons.Filled.Cabin, "Where you can stay") {
            MapKit.keepLand(setOf("blm", "free", "ltva", "trust", "crit")); MapKit.keepPlaces(setOf("camp", "water")); MapKit.keepRoutes(emptySet()); MapKit.keepExtras(MapKit.extras - "mines")
        }
        Preset("Off-road", Icons.Filled.DirectionsCar, "Land and routes") {
            MapKit.keepLand(setOf("blm", "trust", "mil", "refuge", "crit")); MapKit.keepPlaces(setOf("see")); MapKit.keepRoutes(setOf("blm", "off")); MapKit.keepExtras(MapKit.extras - "mines")
        }
        Preset("Exploring", Icons.Filled.Hiking, "Sights, trails, mines") {
            MapKit.keepLand(setOf("blm", "trust")); MapKit.keepPlaces(setOf("see")); MapKit.keepRoutes(setOf("hike", "off")); MapKit.keepExtras(MapKit.extras + "mines")
        }
    }
    Small("A quick pick sets the switches below. Change any of them afterwards.")
    LayerPart("Who manages the land", "Shaded areas. Tap any spot on the map to ask whose land it is.") {
        for (l in landLayers) LayerRow(l.name, l.about, l.id in MapKit.land, { MapKit.keepLand(MapKit.land.flip(l.id)) }) { Patch(l.color, l.dashed) }
    }
    LayerPart("Property", "From the county assessor. Not a survey or a legal boundary.") {
        LayerRow("Property lines and addresses", "Parcel outlines in La Paz County. They appear by themselves when you zoom in close; tap inside one for its street address, parcel number and the county's own map.", Parcels.on, { Parcels.turn(!Parcels.on) }) { Patch(0xFF1A1A1A.toInt(), false) }
    }
    LayerPart("Across the whole country", "This comes live from BLM, so it needs a signal.") {
        LayerRow("Public land everywhere", "BLM's national map of who manages the land. Yellow is BLM, as it is here. It carries the colors on past this area when you zoom out.", MapKit.national, { MapKit.keepNational(!MapKit.national) }) { Patch(0xFFB58900.toInt(), false) }
    }
    LayerPart("Trails and routes", "A line on the map does not mean a route is open, legal for your vehicle or passable.") {
        for (r in routeLayers) {
            val n = MapKit.trailCounts[r.id]
            LayerRow(if (n != null && r.id in MapKit.routes) "${r.name} $n" else r.name, r.about, r.id in MapKit.routes, { MapKit.keepRoutes(MapKit.routes.flip(r.id)) }) { Dash(r.color) }
        }
    }
    LayerPart("Places from the guide", "") {
        for (g in pinGroups) LayerRow(g.name, g.about, g.id in MapKit.places, { MapKit.keepPlaces(MapKit.places.flip(g.id)) }) { GuideIcon(g.icon, Color(g.color), 28.dp) }
    }
    LayerPart("Live from the agencies", "These need a signal. A fire outline can lag the fire: follow evacuation orders and road closures, not this map.") {
        LayerRow("Wildfires", "Outlines of fires burning now within about 400 miles, from the National Interagency Fire Center.", "fire" in MapKit.extras, { MapKit.keepExtras(MapKit.extras.flip("fire")) }) { Patch(fireColor, false) }
        LayerRow("Wilderness areas", "BLM wilderness areas within about 400 miles. No vehicles or bikes inside.", "wild" in MapKit.extras, { MapKit.keepExtras(MapKit.extras.flip("wild")) }) { Patch(wildColor, true) }
    }
    LayerPart("Mining history", "Positions are approximate and many sites are on private land or active claims. Stay out of shafts and tunnels.") {
        LayerRow("Old mines and prospects", "Every mine, prospect and mineral find in the US Geological Survey's public records near Quartzsite.", "mines" in MapKit.extras, { MapKit.keepExtras(MapKit.extras.flip("mines")) }) { GuideIcon("hammer", Color(mineColor), 28.dp) }
        LayerRow("Mining districts", "The historic districts the records name. There are no official outlines, so each dashed line is only drawn around the mines recorded in that district.", "districts" in MapKit.extras, { MapKit.keepExtras(MapKit.extras.flip("districts")) }) { Patch(mineColor, true) }
    }
    WideButton("Show the map", Icons.Filled.Map, onClick = close)
}

@Composable
private fun RowScope.Preset(title: String, icon: ImageVector, about: String, apply: () -> Unit) {
    Column(Modifier.weight(1f).fillMaxHeight().clip(RoundedCornerShape(12.dp)).background(Look.primary).clickable(role = Role.Button, onClick = apply).padding(6.dp, 10.dp), Arrangement.spacedBy(3.dp), Alignment.CenterHorizontally) {
        Icon(icon, null, tint = Color.White)
        Text(title, color = Color.White, fontSize = 14.sp, fontWeight = FontWeight.Bold)
        Text(about, color = Color(0xE6FFFFFF), fontSize = 11.sp, lineHeight = 14.sp, textAlign = TextAlign.Center)
    }
}

// What a tapped mine shows: the record's few facts, a safety note, and the way to the full USGS record.
@Composable
fun MineScreen(mine: Mine, close: () -> Unit) {
    val context = LocalContext.current
    OverScreen(mine.name, close) {
        Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) {
            for ((name, value) in listOf("Mining district" to mine.district, "Minerals" to mine.minerals, "Record says" to mine.status, "Workings" to mine.workings, "Position" to String.format(Locale.US, "%.4f, %.4f", mine.lat, mine.lon)))
                if (value.isNotEmpty()) Column { Small(name, weight = FontWeight.SemiBold); Body(value) }
        }
        Body("Stay out of old mine shafts and tunnels. They collapse, hold bad air and hide drops.", color = Color(0xFFB3261E), weight = FontWeight.SemiBold)
        WideButton("Directions", Icons.Filled.Directions) { context.directions("${mine.lat},${mine.lon}") }
        WideButton("Open the USGS record", Icons.AutoMirrored.Filled.OpenInNew, strong = false) { context.openWeb("https://mrdata.usgs.gov/mrds/show-mrds.php?dep_id=" + mine.id) }
        Small("From the US Geological Survey's public mineral records. Positions can be off by a quarter mile or more, and a record does not mean the ground is open to the public: many old mines are on private land or active claims.")
    }
}
