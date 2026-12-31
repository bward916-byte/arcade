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
import org.maplibre.android.style.layers.SymbolLayer
import org.maplibre.android.style.sources.GeoJsonOptions
import org.maplibre.android.style.sources.GeoJsonSource

private const val WHITE = android.graphics.Color.WHITE
private const val EMPTY = "{\"type\":\"FeatureCollection\",\"features\":[]}"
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

    fun style(context: Context, satellite: Boolean): Style.Builder {
        if (satellite) return Style.Builder().fromJson(SATELLITE)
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
private fun Style.data(id: String, json: String?) { if (isFullyLoaded) (getSource(id) as? GeoJsonSource)?.setGeoJson(json ?: EMPTY) }
private fun same(key: String, value: String): Expression = Expression.eq(Expression.get(key), Expression.literal(value))
private fun differs(key: String, value: String): Expression = Expression.neq(Expression.get(key), Expression.literal(value))

private val routeColors = mapOf("blm-road" to 0xFFE8590C.toInt(), "blm-trail" to 0xFFC2185B.toInt(), "blm-limited" to 0xFF7048E8.toInt(), "off" to 0xFF1E40AF.toInt(), "hike" to 0xFF15803D.toInt())

// Adds the app's own layers to a base map: land underneath the place names, routes over it, pins on top.
private fun dress(style: Style, context: Context) {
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
    style.addLayer(SymbolLayer("pin-name", "pin").withProperties(textField("{name}"), textFont(plain), textSize(12f), textOffset(arrayOf(0f, 1.6f)), textAnchor(Property.TEXT_ANCHOR_TOP), textMaxWidth(9f), textColor(0xFF1B1A22.toInt()), textHaloColor(WHITE), textHaloWidth(1.6f)))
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

// The Map tab's map.
@Composable
fun CampMap(pins: List<Pin>, me: Location?, onPin: (Pin) -> Unit, onMine: (Mine) -> Unit, onArea: (String, String) -> Unit, onGround: (LatLng) -> Unit, onHold: (LatLng) -> Unit) {
    val context = LocalContext.current
    val view = rememberMapView()
    var map by remember { mutableStateOf<MapLibreMap?>(null) }
    var style by remember { mutableStateOf<Style?>(null) }
    val nowPins by rememberUpdatedState(pins)
    val pinned by rememberUpdatedState(onPin)
    val mined by rememberUpdatedState(onMine)
    val area by rememberUpdatedState(onArea)
    val ground by rememberUpdatedState(onGround)
    val hold by rememberUpdatedState(onHold)

    AndroidView({ view }, Modifier.fillMaxSize())
    LaunchedEffect(view) {
        view.getMapAsync { m ->
            m.cameraPosition = MapKit.camera ?: CameraPosition.Builder().target(LatLng(Town.LAT, Town.LON)).zoom(10.3).build()
            m.uiSettings.isTiltGesturesEnabled = false
            m.uiSettings.isRotateGesturesEnabled = false
            m.addOnCameraIdleListener { MapKit.camera = m.cameraPosition }
            m.addOnMapClickListener { at ->
                val p = m.projection.toScreenLocation(at)
                val r = 22 * view.resources.displayMetrics.density
                val box = RectF(p.x - r, p.y - r, p.x + r, p.y + r)
                val name = m.queryRenderedFeatures(box, "pin").firstOrNull()?.getStringProperty("name")
                val pin = nowPins.firstOrNull { it.name == name }
                val id = m.queryRenderedFeatures(box, "mine-one").firstOrNull()?.getStringProperty("id")
                val mine = MapKit.mines.firstOrNull { it.id == id }
                val fire = m.queryRenderedFeatures(p, "fire-fill").firstOrNull()
                val wild = m.queryRenderedFeatures(p, "wild-fill").firstOrNull()
                when {
                    pin != null -> pinned(pin)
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
    LaunchedEffect(map, MapKit.satellite) {
        val m = map ?: return@LaunchedEffect
        style = null
        m.setStyle(BaseMap.style(context, MapKit.satellite)) { s -> dress(s, context); showMe(m, s, context); style = s }
    }
    // Everything below runs again when its own piece changes, or when the base map is swapped.
    val s = style
    LaunchedEffect(s, MapKit.landJson) { s?.data("land", MapKit.landJson) }
    LaunchedEffect(s, MapKit.trails) { s?.data("route", MapKit.trails) }
    LaunchedEffect(s, MapKit.wild) { s?.data("wild", MapKit.wild) }
    LaunchedEffect(s, MapKit.fires) { s?.data("fire", MapKit.fires) }
    LaunchedEffect(s, MapKit.districts) { s?.data("district", MapKit.districts); s?.data("district-name", MapKit.districtNames) }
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
    LaunchedEffect(s, MapKit.land, MapKit.routes, MapKit.extras) {
        if (s == null || !s.isFullyLoaded) return@LaunchedEffect
        fun turn(id: String, on: Boolean) { s.getLayer(id)?.setProperties(shown(on)) }
        for (l in landLayers) { turn("land-${l.id}", l.id in MapKit.land); turn("edge-${l.id}", l.id in MapKit.land) }
        for (k in routeColors.keys) turn("route-$k", k.substringBefore('-') in MapKit.routes)
        for (k in listOf("wild", "fire")) { turn("$k-fill", k in MapKit.extras); turn("$k-line", k in MapKit.extras) }
        for (k in listOf("mine-many", "mine-count", "mine-one")) turn(k, "mines" in MapKit.extras)
        for (k in listOf("district-fill", "district-line", "district-name")) turn(k, "districts" in MapKit.extras)
    }
    LaunchedEffect(map, MapKit.focus) {
        val m = map ?: return@LaunchedEffect
        val p = MapKit.focus ?: return@LaunchedEffect
        m.animateCamera(CameraUpdateFactory.newLatLngZoom(LatLng(p.lat, p.lon), 13.5))
        MapKit.focus = null
    }
    LaunchedEffect(map, s, me) {
        val m = map ?: return@LaunchedEffect
        if (me == null || s == null || !s.isFullyLoaded) return@LaunchedEffect
        showMe(m, s, context)
        m.animateCamera(CameraUpdateFactory.newLatLngZoom(LatLng(me.latitude, me.longitude), maxOf(m.cameraPosition.zoom, 12.5)))
    }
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
            m.setStyle(BaseMap.style(context, false)) { s ->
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
