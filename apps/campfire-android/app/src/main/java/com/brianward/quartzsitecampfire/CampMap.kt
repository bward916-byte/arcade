package com.brianward.quartzsitecampfire

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.RectF
import android.location.Location
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import org.json.JSONArray
import org.json.JSONObject
import org.maplibre.android.camera.CameraPosition
import org.maplibre.android.camera.CameraUpdateFactory
import org.maplibre.android.geometry.LatLng
import org.maplibre.android.geometry.LatLngBounds
import org.maplibre.android.location.LocationComponentActivationOptions
import org.maplibre.android.location.modes.CameraMode
import org.maplibre.android.location.modes.RenderMode
import org.maplibre.android.maps.MapLibreMap
import org.maplibre.android.maps.MapLibreMapOptions
import org.maplibre.android.maps.MapView
import org.maplibre.android.maps.Style
import org.maplibre.android.style.expressions.Expression
import org.maplibre.android.style.layers.CircleLayer
import org.maplibre.android.style.layers.FillLayer
import org.maplibre.android.style.layers.Layer
import org.maplibre.android.style.layers.LineLayer
import org.maplibre.android.style.layers.Property
import org.maplibre.android.style.layers.PropertyFactory.*
import org.maplibre.android.style.layers.PropertyValue
import org.maplibre.android.style.layers.RasterLayer
import org.maplibre.android.style.layers.SymbolLayer
import org.maplibre.android.style.sources.GeoJsonOptions
import org.maplibre.android.style.sources.GeoJsonSource
import org.maplibre.android.style.sources.RasterSource
import org.maplibre.android.style.sources.TileSet
import org.maplibre.geojson.Point

private const val WHITE = android.graphics.Color.WHITE
const val EMPTY = "{\"type\":\"FeatureCollection\",\"features\":[]}"
private val bold = arrayOf("Noto Sans Bold")
private val plain = arrayOf("Noto Sans Regular")

// The base maps. The road map's style is packed in the app when it is built, so the land colours show even with no signal.
object BaseMap {
    private const val LIBERTY = "https://tiles.openfreemap.org/styles/liberty"
    private const val SATELLITE = """{"version":8,"glyphs":"https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf","sources":{
        "sat":{"type":"raster","tiles":["https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}"],"tileSize":256,"maxzoom":18,"attribution":"Imagery © Esri and its data providers"},
        "openmaptiles":{"type":"vector","url":"https://tiles.openfreemap.org/planet"}},"layers":[
        {"id":"sand","type":"background","paint":{"background-color":"#b8a486"}},{"id":"sat","type":"raster","source":"sat"},
        {"id":"roads","type":"line","source":"openmaptiles","source-layer":"transportation","minzoom":9,"filter":["in","class","motorway","trunk","primary","secondary","tertiary","minor","service"],"paint":{"line-color":"#ffffff","line-opacity":0.55,"line-width":["interpolate",["linear"],["zoom"],9,0.6,16,3]}},
        {"id":"roadnames","type":"symbol","source":"openmaptiles","source-layer":"transportation_name","minzoom":12,"layout":{"symbol-placement":"line","text-field":["get","name"],"text-font":["Noto Sans Regular"],"text-size":12},"paint":{"text-color":"#ffffff","text-halo-color":"#222222","text-halo-width":1.4}},
        {"id":"towns","type":"symbol","source":"openmaptiles","source-layer":"place","filter":["in","class","city","town","village","hamlet"],"layout":{"text-field":["get","name"],"text-font":["Noto Sans Bold"],"text-size":14},"paint":{"text-color":"#ffffff","text-halo-color":"#222222","text-halo-width":1.6}}]}"""

    // The topo map draws the squares saved on the phone over the ones from the web, so it works with no signal once saved.
    private fun topo(): String {
        val saved = if (OfflineMap.saved) ""","kept":{"type":"raster","tiles":["file://${OfflineMap.folder.path}/{z}-{x}-{y}.png"],"tileSize":256,"minzoom":8,"maxzoom":14}""" else ""
        val layer = if (OfflineMap.saved) """,{"id":"kept","type":"raster","source":"kept"}""" else ""
        return """{"version":8,"glyphs":"https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf","sources":{"topo":{"type":"raster","tiles":["${OfflineMap.ONLINE}"],"tileSize":256,"maxzoom":16,"attribution":"USGS The National Map"}$saved},
            "layers":[{"id":"sand","type":"background","paint":{"background-color":"#efe9dc"}},{"id":"topo","type":"raster","source":"topo"}$layer]}"""
    }

    fun style(context: Context, base: String): Style.Builder {
        if (base == "topo") return Style.Builder().fromJson(topo())
        if (base == "sat") return Style.Builder().fromJson(SATELLITE)
        val packed = runCatching { context.assets.open("liberty.json").bufferedReader().use { it.readText() } }.getOrNull()
        return if (packed != null) Style.Builder().fromJson(packed) else Style.Builder().fromUri(LIBERTY)
    }
}

// A map view that follows the screen's life: it stops drawing when the app is put away and is let go when it leaves the screen.
@Composable
fun rememberMapView(): MapView {
    val context = LocalContext.current
    val view = remember {
        MapView(context, MapLibreMapOptions.createFromAttributes(context).textureMode(true).attributionEnabled(true).logoEnabled(false)).also { it.onCreate(null) }
    }
    val owner = LocalLifecycleOwner.current
    DisposableEffect(owner) {
        var started = false
        var resumed = false
        fun pause() { if (resumed) { view.onPause(); resumed = false } }
        fun stop() { pause(); if (started) { view.onStop(); started = false } }
        val watch = LifecycleEventObserver { _, e ->
            when (e) {
                Lifecycle.Event.ON_START -> if (!started) { view.onStart(); started = true }
                Lifecycle.Event.ON_RESUME -> if (!resumed) { view.onResume(); resumed = true }
                Lifecycle.Event.ON_PAUSE -> pause()
                Lifecycle.Event.ON_STOP -> stop()
                else -> {}
            }
        }
        owner.lifecycle.addObserver(watch)
        onDispose { owner.lifecycle.removeObserver(watch); stop(); view.onDestroy() }
    }
    return view
}

private fun shown(on: Boolean): PropertyValue<String> = visibility(if (on) Property.VISIBLE else Property.NONE)
// A base map that has been swapped out must not be touched again, so each change checks that its map is still the one showing.
fun Style.data(id: String, json: String?) { if (isFullyLoaded) (getSource(id) as? GeoJsonSource)?.setGeoJson(json ?: EMPTY) }
private fun same(key: String, value: String): Expression = Expression.eq(Expression.get(key), Expression.literal(value))
private fun differs(key: String, value: String): Expression = Expression.neq(Expression.get(key), Expression.literal(value))

private val routeColors = mapOf("blm-road" to 0xFFE8590C.toInt(), "blm-trail" to 0xFFC2185B.toInt(), "blm-limited" to 0xFF7048E8.toInt(), "off" to 0xFF1E40AF.toInt(), "hike" to 0xFF15803D.toInt())

// Adds the app's own layers to a base map: land underneath the place names, routes over it, pins on top.
private fun dress(style: Style, context: Context, base: String) {
    val below = style.layers.firstOrNull { it is SymbolLayer }?.id
    fun add(layer: Layer) { if (below != null) style.addLayerBelow(layer, below) else style.addLayer(layer) }
    for (id in listOf("wild", "fire", "land", "district", "route")) style.addSource(GeoJsonSource(id, EMPTY, GeoJsonOptions().withTolerance(0.2f)))
    for ((id, color, fill) in listOf(Triple("wild", wildColor, 0.16f), Triple("fire", fireColor, 0.3f))) {
        add(FillLayer("$id-fill", id).withProperties(fillColor(color), fillOpacity(fill), shown(false)))
        val line = LineLayer("$id-line", id).withProperties(lineColor(color), lineWidth(2f), shown(false))
        if (id == "wild") line.setProperties(lineDasharray(arrayOf(3f, 2f)))
        add(line)
    }
    for (l in landLayers) {
        if (l.fill > 0) add(FillLayer("land-${l.id}", "land").withFilter(Expression.all(same("k", l.id), differs("part", "edge"))).withProperties(fillColor(l.color), fillOpacity(l.fill), shown(false)))
        val line = LineLayer("edge-${l.id}", "land").withFilter(Expression.all(same("k", l.id), differs("part", "fill"))).withProperties(lineColor(l.color), lineWidth(if (l.id == "trust") 1f else 2f), shown(false))
        if (l.dashed) line.setProperties(lineDasharray(arrayOf(3f, 2f)))
        add(line)
    }
    add(FillLayer("district-fill", "district").withProperties(fillColor(mineColor), fillOpacity(0.08f), shown(false)))
    add(LineLayer("district-line", "district").withProperties(lineColor(mineColor), lineWidth(1.6f), lineDasharray(arrayOf(2f, 2.5f)), shown(false)))
    for ((k, color) in routeColors) {
        // Hiking trails are short, so they are drawn thick. Off-road tracks are dotted, as on the website.
        val line = LineLayer("route-$k", "route").withFilter(same("k", k)).withProperties(lineColor(color), lineWidth(if (k == "hike") 4f else if (k == "off") 2f else 1.7f), shown(false))
        if (k == "off") line.setProperties(lineDasharray(arrayOf(1.2f, 2f)))
        add(line)
    }
    // Property lines, and the lot that was tapped.
    style.addSource(GeoJsonSource("parcel", EMPTY)); style.addSource(GeoJsonSource("parcel-pick", EMPTY)); style.addSource(GeoJsonSource("open", EMPTY))
    add(LineLayer("parcel", "parcel").withProperties(lineColor(if (base == "sat") WHITE else 0xFF1A1A1A.toInt()), lineWidth(1.1f)))
    add(FillLayer("parcel-pick-fill", "parcel-pick").withProperties(fillColor(0xFF1971C2.toInt()), fillOpacity(0.2f)))
    add(LineLayer("parcel-pick", "parcel-pick").withProperties(lineColor(0xFF1971C2.toInt()), lineWidth(3.5f)))
    addTrack(style, context)
    style.addSource(GeoJsonSource("mine", EMPTY, GeoJsonOptions().withCluster(true).withClusterMaxZoom(12).withClusterRadius(46)))
    style.addSource(GeoJsonSource("district-name", EMPTY))
    style.addSource(GeoJsonSource("pin", EMPTY))
    style.addImage("mine", MapKit.pinPicture(context, "hammer", mineColor, 28f))
    style.addLayer(CircleLayer("mine-many", "mine").withFilter(Expression.has("point_count")).withProperties(circleColor(mineColor), circleRadius(15f), circleStrokeColor(WHITE), circleStrokeWidth(2f), shown(false)))
    style.addLayer(SymbolLayer("mine-count", "mine").withFilter(Expression.has("point_count")).withProperties(textField("{point_count}"), textFont(bold), textSize(12f), textColor(WHITE), textAllowOverlap(true), shown(false)))
    style.addLayer(SymbolLayer("mine-one", "mine").withFilter(Expression.not(Expression.has("point_count"))).withProperties(iconImage("mine"), iconAllowOverlap(true), shown(false)))
    style.addLayer(SymbolLayer("district-name", "district-name").withProperties(textField("{name}"), textFont(bold), textSize(12f), textColor(mineColor), textHaloColor(WHITE), textHaloWidth(1.5f), shown(false)))
    style.addLayer(SymbolLayer("pin", "pin").withProperties(iconImage("{icon}"), iconAllowOverlap(true), iconIgnorePlacement(true)))
    // The names are a layer of their own: they wait for lettering from the web, and the pins must show without it.
    style.addImage("open", MapKit.pinPicture(context, "flag", 0xFFC2431A.toInt(), 40f))
    style.addLayer(SymbolLayer("open", "open").withProperties(iconImage("open"), iconAllowOverlap(true), iconIgnorePlacement(true)))
    style.addLayer(SymbolLayer("pin-name", "pin").withProperties(textField("{name}"), textFont(plain), textSize(12f), textOffset(arrayOf(0f, 1.6f)), textAnchor(Property.TEXT_ANCHOR_TOP), textMaxWidth(9f), textColor(0xFF1B1A22.toInt()), textHaloColor(WHITE), textHaloWidth(1.6f)))
}

// ---- the tracks ----

val speedColors = listOf("#2B6BB0", "#2E9E4F", "#E0A100", "#C72929")
val speedNames = listOf("Under 10 mph", "10 to 20 mph", "20 to 35 mph", "Over 35 mph")

// What the map draws of a track: the line, its marked spots and its two ends. fit is the box to show it in.
class TrackLook(val key: String, val line: String, val spots: String, val fit: LatLngBounds?, val live: Boolean)

private fun coords(pts: List<DoubleArray>): JSONArray = JSONArray().also { a -> for (p in pts) a.put(JSONArray().put(p[1]).put(p[0])) }
private fun stretch(list: JSONArray, pts: List<DoubleArray>, color: String) { if (pts.size > 1) list.put(MapKit.feature("LineString", coords(pts), JSONObject().put("c", color))) }

// A saved track is drawn in stretches, one for each speed, and never across a pause.
fun lineOf(t: SavedTrack): String {
    val list = JSONArray(); val bands = t.speedBands; val cuts = t.breaks.toSet()
    var from = 0
    for (i in 1..t.pts.size) {
        val end = i == t.pts.size
        val turned = !end && i > from + 1 && bands.isNotEmpty() && bands[i] != bands[i - 1]
        if (end || i in cuts) { stretch(list, t.pts.subList(from, i), if (bands.isEmpty()) "#111111" else speedColors[bands[i - 1]]); from = i }
        else if (turned) { stretch(list, t.pts.subList(from, i), speedColors[bands[i - 1]]); from = i - 1 }
    }
    return MapKit.collection(list)
}
fun spotsOf(marks: List<TrackMark>, start: DoubleArray?, end: DoubleArray?): String {
    val list = JSONArray()
    fun add(lat: Double, lon: Double, icon: String, name: String, id: String) { list.put(MapKit.feature("Point", JSONArray().put(lon).put(lat), JSONObject().put("icon", icon).put("name", name).put("id", id))) }
    if (start != null) add(start[0], start[1], "track-start", "", "")
    if (end != null) add(end[0], end[1], "track-end", "", "")
    for (m in marks) add(m.lat, m.lon, if (m.photo != null) "track-photo" else "track-mark", m.name, m.id)
    return MapKit.collection(list)
}
fun boxOf(tracks: List<SavedTrack>): LatLngBounds? {
    val pts = tracks.flatMap { it.pts }
    if (pts.size < 2) return null
    return runCatching { LatLngBounds.from(pts.maxOf { it[0] } + 0.0004, pts.maxOf { it[1] } + 0.0004, pts.minOf { it[0] } - 0.0004, pts.minOf { it[1] } - 0.0004) }.getOrNull()
}
fun lookOf(t: SavedTrack) = TrackLook(t.id + t.edited + t.title, lineOf(t), spotsOf(t.marks, t.pts.firstOrNull(), t.pts.lastOrNull()), boxOf(listOf(t)), false)
fun lookOf(all: List<SavedTrack>): TrackLook {
    val list = JSONArray()
    for (t in all) { val cuts = listOf(0) + t.breaks + t.pts.size; for (i in 1 until cuts.size) if (cuts[i] in cuts[i - 1]..t.pts.size) stretch(list, t.pts.subList(cuts[i - 1], cuts[i]), "#111111") }
    return TrackLook("all" + all.size, MapKit.collection(list), EMPTY, boxOf(all), false)
}

private fun addTrack(style: Style, context: Context) {
    for (id in listOf("track", "tail", "spot")) style.addSource(GeoJsonSource(id, EMPTY, GeoJsonOptions().withTolerance(0.1f)))
    val round = arrayOf(lineCap(Property.LINE_CAP_ROUND), lineJoin(Property.LINE_JOIN_ROUND))
    for (id in listOf("track", "tail")) style.addLayer(LineLayer("$id-halo", id).withProperties(lineColor(WHITE), lineWidth(8f), *round))
    style.addLayer(LineLayer("track-line", "track").withProperties(lineColor(Expression.toColor(Expression.get("c"))), lineWidth(5f), *round))
    // While recording, the line is black dots, so it never looks like a road.
    for (id in listOf("track", "tail")) style.addLayer(LineLayer("$id-dots", id).withProperties(lineColor(0xFF111111.toInt()), lineWidth(5f), lineDasharray(arrayOf(0f, 1.8f)), *round))
    for ((name, icon, color) in listOf(Triple("track-start", "flag", 0xFF2E9E4F.toInt()), Triple("track-end", "flag", 0xFFDB2626.toInt()), Triple("track-mark", "find", 0xFF7B3FB5.toInt()), Triple("track-photo", "photo", 0xFF7B3FB5.toInt())))
        style.addImage(name, MapKit.pinPicture(context, icon, color, 30f))
    style.addLayer(SymbolLayer("spot", "spot").withProperties(iconImage("{icon}"), iconAllowOverlap(true), iconIgnorePlacement(true)))
    style.addLayer(SymbolLayer("spot-name", "spot").withProperties(textField("{name}"), textFont(bold), textSize(12f), textOffset(arrayOf(0f, 1.5f)), textAnchor(Property.TEXT_ANCHOR_TOP), textColor(0xFF1B1A22.toInt()), textHaloColor(WHITE), textHaloWidth(1.6f)))
}

@SuppressLint("MissingPermission")
private fun showMe(map: MapLibreMap, style: Style, context: Context) {
    if (!context.mayLocate()) return
    runCatching {
        val dot = map.locationComponent
        dot.activateLocationComponent(LocationComponentActivationOptions.builder(context, style).useDefaultLocationEngine(true).build())
        dot.isLocationComponentEnabled = true
        dot.renderMode = RenderMode.NORMAL
        dot.cameraMode = CameraMode.NONE
    }
}

// What a map shows. The Map tab's choices are the person's own; the tracker has a set of its own.
class MapShows(val name: String, val base: String, val land: Set<String>, val routes: Set<String>, val extras: Set<String>, val national: Boolean, val parcels: Boolean)

// The app's map, used by the Map tab and the tracker.
@Composable
fun CampMap(shows: MapShows, pins: List<Pin>, me: Location?, onPin: (Pin) -> Unit = {}, onMine: (Mine) -> Unit = {}, onArea: (String, String) -> Unit = { _, _ -> }, onGround: (LatLng) -> Unit = {}, onHold: (LatLng) -> Unit = {},
            track: TrackLook? = null, onSpot: (String) -> Unit = {}, follow: Boolean = false) {
    val context = LocalContext.current
    val view = rememberMapView()
    var map by remember { mutableStateOf<MapLibreMap?>(null) }
    var style by remember { mutableStateOf<Style?>(null) }
    var touched by remember { mutableLongStateOf(0L) }
    val nowPins by rememberUpdatedState(pins)
    val now by rememberUpdatedState(shows)
    val pinned by rememberUpdatedState(onPin)
    val mined by rememberUpdatedState(onMine)
    val area by rememberUpdatedState(onArea)
    val ground by rememberUpdatedState(onGround)
    val hold by rememberUpdatedState(onHold)
    val spotted by rememberUpdatedState(onSpot)

    AndroidView({ view }, Modifier.fillMaxSize())
    LaunchedEffect(view) {
        view.getMapAsync { m ->
            m.cameraPosition = MapKit.cameras[shows.name] ?: CameraPosition.Builder().target(LatLng(Town.LAT, Town.LON)).zoom(10.3).build()
            m.uiSettings.isTiltGesturesEnabled = false
            m.uiSettings.isRotateGesturesEnabled = false
            fun moved() {
                MapKit.cameras[now.name] = m.cameraPosition
                if (now.parcels) m.projection.visibleRegion.latLngBounds.let { Parcels.moved(it.latitudeSouth, it.latitudeNorth, it.longitudeWest, it.longitudeEast) }
            }
            m.addOnCameraIdleListener { moved() }
            m.addOnCameraMoveStartedListener { why -> if (why == MapLibreMap.OnCameraMoveStartedListener.REASON_API_GESTURE) touched = System.currentTimeMillis() }
            m.addOnMapClickListener { at ->
                val p = m.projection.toScreenLocation(at)
                val r = 22 * view.resources.displayMetrics.density
                val box = RectF(p.x - r, p.y - r, p.x + r, p.y + r)
                val name = m.queryRenderedFeatures(box, "pin").firstOrNull()?.getStringProperty("name")
                val pin = nowPins.firstOrNull { it.name == name }
                val spot = m.queryRenderedFeatures(box, "spot").mapNotNull { it.getStringProperty("id") }.firstOrNull { it.isNotEmpty() }
                val id = m.queryRenderedFeatures(box, "mine-one").firstOrNull()?.getStringProperty("id")
                val mine = MapKit.mines.firstOrNull { it.id == id }
                val fire = m.queryRenderedFeatures(p, "fire-fill").firstOrNull()
                val wild = m.queryRenderedFeatures(p, "wild-fill").firstOrNull()
                when {
                    pin != null -> pinned(pin)
                    spot != null -> spotted(spot)
                    mine != null -> mined(mine)
                    m.queryRenderedFeatures(box, "mine-many").isNotEmpty() -> m.animateCamera(CameraUpdateFactory.newLatLngZoom(at, m.cameraPosition.zoom + 2))
                    fire != null -> area("fire", if (fire.hasNonNullValueForProperty("poly_IncidentName")) fire.getStringProperty("poly_IncidentName") else "")
                    wild != null -> area("wild", if (wild.hasNonNullValueForProperty("NLCS_NAME")) wild.getStringProperty("NLCS_NAME") else "")
                    else -> ground(at)
                }
                true
            }
            m.addOnMapLongClickListener { at -> hold(at); true }
            map = m
        }
    }
    LaunchedEffect(map, shows.base, OfflineMap.saved && shows.base == "topo") {
        val m = map ?: return@LaunchedEffect
        style = null
        m.setStyle(BaseMap.style(context, shows.base)) { s -> dress(s, context, shows.base); showMe(m, s, context); style = s }
    }
    // Everything below runs again when its own piece changes, or when the base map is swapped.
    val s = style
    LaunchedEffect(s, MapKit.landJson) { s?.data("land", MapKit.landJson) }
    LaunchedEffect(s, MapKit.trails) { s?.data("route", MapKit.trails) }
    LaunchedEffect(s, MapKit.wild) { s?.data("wild", MapKit.wild) }
    LaunchedEffect(s, MapKit.fires) { s?.data("fire", MapKit.fires) }
    LaunchedEffect(s, MapKit.districts) { s?.data("district", MapKit.districts); s?.data("district-name", MapKit.districtNames) }
    LaunchedEffect(s, Parcels.json, shows.parcels) { s?.data("parcel", if (shows.parcels) Parcels.json else null) }
    LaunchedEffect(s, MapKit.open) { s?.data("open", MapKit.open?.takeIf { shows.name == "map" }?.let { MapKit.feature("Point", JSONArray().put(it.lon).put(it.lat), JSONObject()).toString() }) }
    LaunchedEffect(s, Parcels.picked, shows.parcels) { s?.data("parcel-pick", Parcels.picked?.takeIf { shows.parcels }?.let { LandMap(it.shapes, emptyList()).geoJson() }) }
    LaunchedEffect(s, MapKit.mines) {
        val list = JSONArray()
        for (x in MapKit.mines) list.put(MapKit.feature("Point", JSONArray().put(x.lon).put(x.lat), JSONObject().put("id", x.id)))
        s?.data("mine", MapKit.collection(list))
    }
    LaunchedEffect(s, pins) {
        if (s == null || !s.isFullyLoaded) return@LaunchedEffect
        val list = JSONArray()
        val made = HashSet<String>()
        for (p in pins) {
            val g = groupOf(p)
            val picture = "pin-${iconOf(p)}-${g.id}"
            if (made.add(picture)) s.addImage(picture, MapKit.pinPicture(context, iconOf(p), g.color))
            list.put(MapKit.feature("Point", JSONArray().put(p.lon).put(p.lat), JSONObject().put("name", p.name).put("icon", picture)))
        }
        s.data("pin", MapKit.collection(list))
    }
    LaunchedEffect(s, shows.land, shows.routes, shows.extras) {
        if (s == null || !s.isFullyLoaded) return@LaunchedEffect
        fun turn(id: String, on: Boolean) { s.getLayer(id)?.setProperties(shown(on)) }
        for (l in landLayers) { turn("land-${l.id}", l.id in shows.land); turn("edge-${l.id}", l.id in shows.land) }
        for (k in routeColors.keys) turn("route-$k", k.substringBefore('-') in shows.routes)
        for (k in listOf("wild", "fire")) { turn("$k-fill", k in shows.extras); turn("$k-line", k in shows.extras) }
        for (k in listOf("mine-many", "mine-count", "mine-one")) turn(k, "mines" in shows.extras)
        for (k in listOf("district-fill", "district-line", "district-name")) turn(k, "districts" in shows.extras)
    }
    // The national land colours, with the ground of the layers now showing left out. A new set of squares is asked for when those change.
    LaunchedEffect(s, shows.national, shows.land, MapKit.landMap != null) {
        if (s == null || !s.isFullyLoaded) return@LaunchedEffect
        runCatching { s.removeLayer("national"); s.removeSource("national") }
        if (!shows.national || MapKit.landMap == null) return@LaunchedEffect
        s.addSource(RasterSource("national", TileSet("2.2.0", NationalLand.tiles(shows.land)).also { it.setMinZoom(0f); it.setMaxZoom(14f); it.attribution = "Bureau of Land Management" }, 256))
        s.addLayerBelow(RasterLayer("national", "national").withProperties(rasterOpacity(0.45f)), "wild-fill")
    }
    LaunchedEffect(map, MapKit.focus) {
        val m = map ?: return@LaunchedEffect
        val p = MapKit.focus ?: return@LaunchedEffect
        if (shows.name != "map") return@LaunchedEffect
        m.animateCamera(CameraUpdateFactory.newLatLngZoom(LatLng(p.lat, p.lon), if (p.kind == "address") 16.0 else if (p.kind == "far") 9.5 else 13.5))
        MapKit.focus = null
    }
    LaunchedEffect(map, s, me) {
        val m = map ?: return@LaunchedEffect
        if (me == null || s == null || !s.isFullyLoaded) return@LaunchedEffect
        showMe(m, s, context)
        m.animateCamera(CameraUpdateFactory.newLatLngZoom(LatLng(me.latitude, me.longitude), maxOf(m.cameraPosition.zoom, 12.5)))
    }

    // A saved track, or every one of them, drawn and brought into view.
    LaunchedEffect(map, s, track?.key) {
        if (s == null || !s.isFullyLoaded) return@LaunchedEffect
        val live = track?.live == true
        for (id in listOf("track-dots", "tail-dots")) s.getLayer(id)?.setProperties(shown(live))
        s.getLayer("track-line")?.setProperties(shown(!live))
        if (live) return@LaunchedEffect
        s.data("track", track?.line); s.data("tail", null); s.data("spot", track?.spots)
        val fit = track?.fit ?: return@LaunchedEffect
        fun px(dp: Int) = (dp * view.resources.displayMetrics.density).toInt()
        view.post { runCatching { map?.animateCamera(CameraUpdateFactory.newLatLngBounds(fit, px(46), px(46), px(46), px(120))) } }
    }
    // The line being recorded. Long tracks stay light: finished stretches are drawn once, and only the newest part is redrawn.
    if (track?.live == true) {
        var drawn by remember(s) { mutableIntStateOf(-1) }
        LaunchedEffect(s, Recorder.steps, Recorder.marks.size) {
            if (s == null || !s.isFullyLoaded) return@LaunchedEffect
            val pts = Recorder.points; val cuts = Recorder.breaks.toList()
            fun lines(from: Int, to: Int): String {
                val list = JSONArray(); val edges = listOf(from) + cuts.filter { it in from + 1 until to } + to
                for (i in 1 until edges.size) stretch(list, pts.subList(edges[i - 1], edges[i]).toList(), "#111111")
                return MapKit.collection(list)
            }
            val settled = pts.size / 200 * 200
            if (settled != drawn) { drawn = settled; s.data("track", if (settled > 1) lines(0, settled) else null) }
            s.data("tail", lines(maxOf(0, settled - 1), pts.size))
            s.data("spot", spotsOf(Recorder.marks.toList(), pts.firstOrNull(), null))
        }
    }
    // While recording, the map keeps you in the middle. Moving it by hand is respected for 12 seconds, then it follows again.
    LaunchedEffect(map, s, follow, touched) {
        val m = map ?: return@LaunchedEffect
        if (s == null || !follow) return@LaunchedEffect
        val left = 12_000 - (System.currentTimeMillis() - touched)
        if (left > 0) kotlinx.coroutines.delay(left)
        if (!s.isFullyLoaded || !context.mayLocate()) return@LaunchedEffect
        runCatching {
            if (!m.locationComponent.isLocationComponentActivated) showMe(m, s, context)
            m.locationComponent.setCameraMode(CameraMode.TRACKING, 700L, maxOf(m.cameraPosition.zoom, 14.0), null, null, null)
        }
    }
    LaunchedEffect(map, follow) { if (!follow) map?.let { m -> runCatching { if (m.locationComponent.isLocationComponentActivated) m.locationComponent.cameraMode = CameraMode.NONE } } }
}

// The numbered places of a guide page on a map. It opens on the ones in and near town.
@SuppressLint("ClickableViewAccessibility")
@Composable
fun PageMap(items: List<PlaceItem>, tint: Color, pick: (PlaceItem) -> Unit) {
    val context = LocalContext.current
    val view = rememberMapView()
    var map by remember { mutableStateOf<MapLibreMap?>(null) }
    var style by remember { mutableStateOf<Style?>(null) }
    val now by rememberUpdatedState(items)
    val picked by rememberUpdatedState(pick)
    AndroidView({ view.apply { setOnTouchListener { v, _ -> v.parent?.requestDisallowInterceptTouchEvent(true); false } } }, Modifier.fillMaxWidth().height(290.dp).clip(RoundedCornerShape(16.dp)))
    LaunchedEffect(view) {
        view.getMapAsync { m ->
            m.uiSettings.isTiltGesturesEnabled = false
            m.uiSettings.isRotateGesturesEnabled = false
            m.cameraPosition = CameraPosition.Builder().target(LatLng(33.6655, -114.22)).zoom(12.0).build()
            m.addOnMapClickListener { at ->
                val p = m.projection.toScreenLocation(at)
                val r = 14 * view.resources.displayMetrics.density
                val id = m.queryRenderedFeatures(RectF(p.x - r, p.y - r, p.x + r, p.y + r), "spots").firstOrNull()?.getStringProperty("id")
                now.firstOrNull { it.id == id }?.let { picked(it) }
                true
            }
            m.setStyle(BaseMap.style(context, "street")) { s ->
                s.addSource(GeoJsonSource("spots", EMPTY))
                s.addLayer(CircleLayer("spots", "spots").withProperties(circleColor(tint.toArgb()), circleRadius(14f), circleStrokeColor(WHITE), circleStrokeWidth(2f)))
                s.addLayer(SymbolLayer("numbers", "spots").withProperties(textField("{n}"), textFont(bold), textSize(13f), textColor(WHITE), textAllowOverlap(true), textIgnorePlacement(true)))
                style = s
            }
            map = m
        }
    }
    LaunchedEffect(style, items) {
        val s = style ?: return@LaunchedEffect
        val m = map ?: return@LaunchedEffect
        val list = JSONArray()
        for (i in items) i.at?.let { at -> list.put(MapKit.feature("Point", JSONArray().put(at.second).put(at.first), JSONObject().put("id", i.id).put("n", (i.number ?: 0).toString()))) }
        s.data("spots", MapKit.collection(list))
        val spots = items.mapNotNull { it.at }.map { LatLng(it.first, it.second) }
        val town = LatLng(33.6655, -114.22)
        val use = spots.filter { it.distanceTo(town) < 9700 }.ifEmpty { spots }
        val pad = (38 * view.resources.displayMetrics.density).toInt()
        if (use.size == 1) m.moveCamera(CameraUpdateFactory.newLatLngZoom(use[0], 13.5))
        else if (use.size > 1) runCatching { m.moveCamera(CameraUpdateFactory.newLatLngBounds(LatLngBounds.Builder().includes(use).build(), pad)) }
    }
}

// The replay's map: the whole track, and a rig that drives along it. The place comes straight from the replay, frame by frame.
@Composable
fun ReplayMap(track: SavedTrack, satellite: Boolean, at: () -> DoubleArray, onSpot: (String) -> Unit) {
    val context = LocalContext.current
    val view = rememberMapView()
    var map by remember { mutableStateOf<MapLibreMap?>(null) }
    var style by remember { mutableStateOf<Style?>(null) }
    val spotted by rememberUpdatedState(onSpot)
    val look = remember(track.id) { lookOf(track) }
    AndroidView({ view }, Modifier.fillMaxSize())
    LaunchedEffect(view) {
        view.getMapAsync { m ->
            m.uiSettings.isTiltGesturesEnabled = false; m.uiSettings.isRotateGesturesEnabled = false
            look.fit?.let { m.cameraPosition = CameraPosition.Builder().target(it.center).zoom(11.0).build() }
            m.addOnMapClickListener { p ->
                val c = m.projection.toScreenLocation(p); val r = 22 * view.resources.displayMetrics.density
                m.queryRenderedFeatures(RectF(c.x - r, c.y - r, c.x + r, c.y + r), "spot").mapNotNull { it.getStringProperty("id") }.firstOrNull { it.isNotEmpty() }?.let { spotted(it) }
                true
            }
            map = m
        }
    }
    LaunchedEffect(map, satellite) {
        val m = map ?: return@LaunchedEffect
        style = null
        m.setStyle(BaseMap.style(context, if (satellite) "sat" else "street")) { s ->
            addTrack(s, context)
            for (id in listOf("track-dots", "tail-dots")) s.getLayer(id)?.setProperties(shown(false))
            s.addImage("rider", MapKit.pinPicture(context, "sxs", 0xFFE08A1E.toInt(), 42f))
            s.addSource(GeoJsonSource("rider", EMPTY))
            s.addLayer(SymbolLayer("rider", "rider").withProperties(iconImage("rider"), iconAllowOverlap(true), iconIgnorePlacement(true)))
            s.data("track", look.line); s.data("spot", look.spots)
            style = s
        }
    }
    LaunchedEffect(style) {
        val s = style ?: return@LaunchedEffect; val m = map ?: return@LaunchedEffect
        look.fit?.let { fit -> runCatching { m.moveCamera(CameraUpdateFactory.newLatLngBounds(fit, (44 * view.resources.displayMetrics.density).toInt())) } }
        val rider = s.getSource("rider") as? GeoJsonSource ?: return@LaunchedEffect
        snapshotFlow { at() }.collect { p ->
            if (!s.isFullyLoaded) return@collect
            rider.setGeoJson(Point.fromLngLat(p[1], p[0]))
            val c = m.projection.toScreenLocation(LatLng(p[0], p[1]))
            if (view.width > 0 && (c.x < view.width * 0.08f || c.x > view.width * 0.92f || c.y < view.height * 0.1f || c.y > view.height * 0.9f)) m.easeCamera(CameraUpdateFactory.newLatLng(LatLng(p[0], p[1])), 500)
        }
    }
}

// A small map of one place: a pin for the exact spot, or a circle with the spot somewhere inside it. radius is in metres.
@Composable
fun SpotMap(lat: Double, lon: Double, radius: Double) {
    val context = LocalContext.current
    val view = rememberMapView()
    // The clear sheet on top lets a finger that lands on the map still scroll the page.
    androidx.compose.foundation.layout.Box(Modifier.fillMaxWidth().height(230.dp).clip(RoundedCornerShape(14.dp))) {
        AndroidView({ view }, Modifier.fillMaxSize())
        androidx.compose.foundation.layout.Box(Modifier.fillMaxSize().pointerInput(Unit) {})
    }
    Small("Map: OpenFreeMap, OpenMapTiles. Data from OpenStreetMap.")
    LaunchedEffect(view, lat, lon, radius) {
        view.getMapAsync { m ->
            m.uiSettings.isTiltGesturesEnabled = false; m.uiSettings.isRotateGesturesEnabled = false; m.uiSettings.isScrollGesturesEnabled = false
            m.cameraPosition = CameraPosition.Builder().target(LatLng(lat, lon)).zoom(if (radius > 0) 12.3 else 13.8).build()
            m.setStyle(BaseMap.style(context, "street")) { s ->
                val ring = JSONArray()
                for (i in 0..64) { val a = i / 64.0 * 2 * Math.PI; ring.put(JSONArray().put(lon + radius * Math.cos(a) / (111_320 * Math.cos(Math.toRadians(lat)))).put(lat + radius * Math.sin(a) / 110_574)) }
                s.addSource(GeoJsonSource("ring", if (radius > 0) MapKit.feature("Polygon", JSONArray().put(ring), JSONObject()).toString() else EMPTY))
                s.addLayer(FillLayer("ring-fill", "ring").withProperties(fillColor(0xFF0A6F69.toInt()), fillOpacity(0.2f)))
                s.addLayer(LineLayer("ring", "ring").withProperties(lineColor(0xFF0A6F69.toInt()), lineWidth(2f), lineDasharray(arrayOf(3f, 2f))))
                s.addImage("here", MapKit.pinPicture(context, "flag", 0xFFC2431A.toInt(), 38f))
                s.addSource(GeoJsonSource("here", if (radius > 0) EMPTY else MapKit.feature("Point", JSONArray().put(lon).put(lat), JSONObject()).toString()))
                s.addLayer(SymbolLayer("here", "here").withProperties(iconImage("here"), iconAllowOverlap(true)))
            }
        }
    }
}

// A satellite map that slides under a pin fixed at its middle. Wherever the map stops, that is the spot. jump moves it by hand.
@Composable
fun PinMap(start: LatLng, jump: Int, circle: Boolean, modifier: Modifier, moved: (LatLng) -> Unit) {
    val context = LocalContext.current
    val view = rememberMapView()
    var map by remember { mutableStateOf<MapLibreMap?>(null) }
    var metres by remember { mutableDoubleStateOf(10.0) }       // metres to one screen point
    val tell by rememberUpdatedState(moved)
    androidx.compose.foundation.layout.Box(modifier) {
        AndroidView({ view }, Modifier.fillMaxSize())
        androidx.compose.foundation.Canvas(Modifier.fillMaxSize()) {
            if (circle) {
                val r = (1200 / metres).toFloat()
                drawCircle(Color(0x330A6F69), r); drawCircle(Color.White, r, style = androidx.compose.ui.graphics.drawscope.Stroke(2.dp.toPx(), pathEffect = androidx.compose.ui.graphics.PathEffect.dashPathEffect(floatArrayOf(18f, 12f))))
            }
            val tip = center; val head = center.copy(y = center.y - 30.dp.toPx())
            drawLine(Color.White, tip, head, 6.dp.toPx()); drawLine(Color(0xFFC62828), tip, head, 3.dp.toPx())
            drawCircle(Color.White, 12.dp.toPx(), head); drawCircle(Color(0xFFC62828), 10.dp.toPx(), head)
        }
    }
    LaunchedEffect(view) {
        view.getMapAsync { m ->
            m.uiSettings.isTiltGesturesEnabled = false; m.uiSettings.isRotateGesturesEnabled = false
            m.cameraPosition = CameraPosition.Builder().target(start).zoom(13.0).build()
            fun look() { m.cameraPosition.target?.let { metres = m.projection.getMetersPerPixelAtLatitude(it.latitude) } }
            m.addOnCameraMoveListener { look() }
            m.addOnCameraIdleListener { look(); m.cameraPosition.target?.let { tell(it) } }
            m.setStyle(BaseMap.style(context, "sat")) { look() }
            map = m
        }
    }
    LaunchedEffect(jump) { if (jump > 0) map?.animateCamera(CameraUpdateFactory.newLatLngZoom(start, 15.0)) }
}
