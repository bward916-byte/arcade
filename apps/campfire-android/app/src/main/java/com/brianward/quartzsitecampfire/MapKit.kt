package com.brianward.quartzsitecampfire

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.content.ContextCompat
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import org.maplibre.android.MapLibre
import org.maplibre.android.camera.CameraPosition
import org.maplibre.android.module.http.HttpRequestUtil

// One kind of place on the map: its switch, its colour and what it holds.
class PinGroup(val id: String, val name: String, val kinds: List<String>, val icon: String, val color: Int, val about: String)

val pinGroups = listOf(
    PinGroup("camp", "Camping", listOf("ltva", "free"), "tent", 0xFF0F766E.toInt(), "Long-term areas, free 14-day areas and campgrounds."),
    PinGroup("water", "Dump and water", listOf("water"), "drop", 0xFF0E7490.toInt(), "Dump stations, water fills and trash."),
    PinGroup("svc", "Services", listOf("svc"), "tool", 0xFF2563A8.toInt(), "RV parks, motels, propane, fuel, repairs, laundry and more."),
    PinGroup("food", "Food", listOf("food"), "eat", 0xFFC2571A.toInt(), "Places to eat."),
    PinGroup("med", "Medical", listOf("med"), "plus", 0xFFB3261E.toInt(), "Clinics, hospitals, urgent care, pharmacies."),
    PinGroup("see", "Sights and trips", listOf("see"), "find", 0xFF6D4AA8.toInt(), "Sights, ghost towns, rockhounding spots and day trips."))

// The site files dump stations under services; on the map they have a switch of their own.
fun groupOf(pin: Pin): PinGroup {
    val kind = if (pin.list == "Dump and water") "water" else pin.kind
    return pinGroups.firstOrNull { kind in it.kinds } ?: pinGroups.last()
}

// The picture on a pin. The site names an icon for each kind of place; this is the matching drawing in the app.
fun iconOf(pin: Pin): String = when (pin.icon) {
    "tent" -> "tent"
    "gem" -> "gem"
    "tire" -> "tire"
    "drop" -> "drop"
    "pump" -> "fuel"
    "mail" -> "mail"
    "cart" -> "cart"
    "fork" -> "eat"
    "wrench" -> "tool"
    "cross" -> "plus"
    "bus" -> "bus"
    "heart" -> "heart"
    "flame" -> "tank"
    "spot" -> "find"
    else -> if (pin.kind == "see") "gem" else groupOf(pin).icon
}

class RouteLayer(val id: String, val name: String, val color: Int, val about: String)

val routeLayers = listOf(
    RouteLayer("blm", "BLM routes", 0xFFE8590C.toInt(), "Roads and trails in BLM's own inventory: orange open to vehicles, pink vehicle trails, purple limited use."),
    RouteLayer("off", "Off-road tracks", 0xFF1E40AF.toInt(), "Dirt two-tracks mapped by volunteers on OpenStreetMap. More of them than BLM lists, but nobody has checked they are legal."),
    RouteLayer("hike", "Hiking trails", 0xFF15803D.toInt(), "Footpaths from OpenStreetMap."))

// One old mine or prospect, from the public USGS mineral records.
data class Mine(val id: String, val name: String, val lat: Double, val lon: Double, val minerals: String, val status: String, val workings: String, val district: String)

const val mineColor = 0xFF78522D.toInt()
const val wildColor = 0xFF2F6B3A.toInt()
const val fireColor = 0xFFC62828.toInt()

// What the map shows, and the layer choices, which are kept between visits.
object MapKit {
    private lateinit var app: Context
    private val memory by lazy { app.getSharedPreferences("layers", Context.MODE_PRIVATE) }

    var land by mutableStateOf(setOf<String>())
        private set
    var places by mutableStateOf(setOf<String>())
        private set
    var routes by mutableStateOf(setOf<String>())
        private set
    var extras by mutableStateOf(setOf<String>())       // mines, districts, wild, fire
        private set
    var hintSeen by mutableStateOf(false)
        private set
    var satellite by mutableStateOf(false)
    var national by mutableStateOf(true)
        private set
    val count get() = land.size + places.size + routes.size + extras.size + (if (national) 1 else 0) + (if (Parcels.on) 1 else 0)

    var landMap by mutableStateOf<LandMap?>(null)
    var landJson by mutableStateOf<String?>(null)
    var trails by mutableStateOf<String?>(null)
    var trailCounts by mutableStateOf(emptyMap<String, Int>())
    var mines by mutableStateOf(emptyList<Mine>())
    var districts by mutableStateOf<String?>(null)
    var districtNames by mutableStateOf<String?>(null)
    var wild by mutableStateOf<String?>(null)
    var fires by mutableStateOf<String?>(null)
    var note by mutableStateOf("")              // a layer that did not load
    var open by mutableStateOf<Pin?>(null)      // the place whose card is showing; it gets a flag even when its layer is off
    var focus by mutableStateOf<Pin?>(null)     // a place picked from the list
    var found by mutableStateOf<FoundPlace?>(null)      // an address or place picked on the Find screen
    val cameras = HashMap<String, CameraPosition>()     // where each map was left

    fun prepare(context: Context) {
        app = context.applicationContext
        MapLibre.getInstance(app)
        HttpRequestUtil.setOkHttpClient(NationalLand.client())
        national = memory.getBoolean("national", true)
        fun load(key: String, first: Set<String>) = memory.getStringSet(key, null)?.toSet() ?: first
        land = load("land", setOf("blm", "free", "ltva", "trust", "crit"))
        places = load("places", setOf("camp", "water"))
        routes = load("routes", emptySet())
        extras = load("extras", emptySet())
        hintSeen = memory.getBoolean("hint", false)
    }

    private fun save(key: String, v: Set<String>) = memory.edit().putStringSet(key, v).apply()
    fun keepLand(v: Set<String>) { land = v; save("land", v) }
    fun keepPlaces(v: Set<String>) { places = v; save("places", v) }
    fun keepRoutes(v: Set<String>) { routes = v; save("routes", v) }
    fun keepExtras(v: Set<String>) { extras = v; save("extras", v) }
    fun keepNational(on: Boolean) { national = on; memory.edit().putBoolean("national", on).apply() }
    fun sawHint() { hintSeen = true; memory.edit().putBoolean("hint", true).apply() }

    // The packed boundaries first, so the map has BLM land at once; then a fresher copy if there is a signal.
    private var freshLand = false
    suspend fun loadLand() {
        if (landMap == null) put(LandMap.load(app))
        if (!freshLand) LandMap.fresh(app)?.let { put(it); freshLand = true }
    }
    private suspend fun put(map: LandMap?) {
        if (map == null) return
        val json = withContext(Dispatchers.Default) { map.geoJson() }
        landMap = map
        landJson = json
    }

    suspend fun loadRoutes() {
        if (trails != null) return
        val raw = Site.kept(app, "trails.json", 7 * 86_400_000L)
        val built = raw?.let { withContext(Dispatchers.Default) { runCatching { routesFrom(it) }.getOrNull() } }
        if (built == null) { note = "The routes did not load. Check your signal."; return }
        note = ""
        trails = built.first
        trailCounts = built.second
    }

    // BLM routes are split three ways: roads open to vehicles, vehicle trails, and limited use.
    fun routesFrom(raw: String): Pair<String, Map<String, Int>> {
        val o = JSONObject(raw)
        val sb = StringBuilder("{\"type\":\"FeatureCollection\",\"features\":[")
        val n = HashMap<String, Int>()
        fun add(kind: String, group: String, text: String) {
            val r = unpack(text)
            if (r.size < 4) return
            if (sb.last() != '[') sb.append(',')
            sb.append("{\"type\":\"Feature\",\"properties\":{\"k\":\"$kind\"},\"geometry\":{\"type\":\"LineString\",\"coordinates\":[")
            for (i in r.indices step 2) { if (i > 0) sb.append(','); sb.append('[').append(r[i]).append(',').append(r[i + 1]).append(']') }
            sb.append("]}}")
            n[group] = (n[group] ?: 0) + 1
        }
        for (k in listOf("off", "hike")) for (row in o.optJSONArray(k).arrays()) add(k, k, row.optString(1))
        val layers = o.strings("blmLayers")
        val seen = HashSet<String>()
        for (row in o.optJSONArray("blm").arrays()) {
            val line = row.optString(1)
            if (!seen.add(line)) continue
            val kind = if (row.optString(3) == "Limited") "blm-limited" else if (layers.getOrElse(row.optInt(2)) { "" }.contains("Trails")) "blm-trail" else "blm-road"
            add(kind, "blm", line)
        }
        return sb.append("]}").toString() to n
    }

    suspend fun loadMines() {
        if (mines.isEmpty()) Site.kept(app, "mines.json")?.let { raw ->
            mines = withContext(Dispatchers.Default) {
                runCatching { JSONArray(raw).arrays().map { Mine(it.optString(6), it.optString(0), it.optDouble(1), it.optDouble(2), it.optString(3), it.optString(4), it.optString(5), it.optString(7)) } }.getOrDefault(emptyList())
            }
        }
        if (mines.isEmpty()) note = "The old mines did not load. Check your signal."
        if (districts == null) Site.kept(app, "districts.json")?.let { raw -> runCatching { readDistricts(raw) } }
    }
    private fun readDistricts(raw: String) {
        val shapes = JSONArray()
        val names = JSONArray()
        for (r in JSONArray(raw).arrays()) {
            val pts = r.optJSONArray(4).arrays().map { it.numbers() }.filter { it.size > 1 }
            if (pts.size < 3) continue
            val ring = JSONArray()
            for (p in pts + listOf(pts.first())) ring.put(JSONArray().put(p[1]).put(p[0]))
            shapes.put(feature("Polygon", JSONArray().put(ring), JSONObject()))
            names.put(feature("Point", JSONArray().put(r.optDouble(3)).put(r.optDouble(2)), JSONObject().put("name", r.optString(0) + " district")))
        }
        districts = collection(shapes)
        districtNames = collection(names)
    }

    // About 400 miles around the town, live from the agencies.
    private const val BOX = "-121.22,27.66,-107.22,39.66"
    private const val ASK = "where=1%3D1&geometry=$BOX&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outSR=4326&f=geojson"
    suspend fun loadWild() {
        if (wild != null) return
        wild = shapes("https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_NLCS_WLD_WSA/MapServer/0/query?$ASK&outFields=NLCS_NAME&maxAllowableOffset=0.003")
        if (wild == null) note = "The wilderness areas did not load. Check your signal."
    }
    suspend fun loadFires() {
        if (fires != null) return
        fires = shapes("https://services3.arcgis.com/T4QMspbfLg3qTGWY/arcgis/rest/services/WFIGS_Interagency_Perimeters_Current/FeatureServer/0/query?$ASK&outFields=poly_IncidentName&maxAllowableOffset=0.002")
        if (fires == null) note = "The wildfires did not load. Check your signal."
    }
    private suspend fun shapes(address: String) = runCatching { Site.fetch(address, wait = 40000) }.getOrNull()?.takeIf { it.contains("FeatureCollection") }

    fun feature(kind: String, at: JSONArray, about: JSONObject): JSONObject =
        JSONObject().put("type", "Feature").put("properties", about).put("geometry", JSONObject().put("type", kind).put("coordinates", at))
    fun collection(list: JSONArray): String = JSONObject().put("type", "FeatureCollection").put("features", list).toString()

    // A round pin: the kind's colour, a white edge and the place's own drawing.
    fun pinPicture(context: Context, icon: String, color: Int, side: Float = 34f): Bitmap {
        val px = (side * context.resources.displayMetrics.density).toInt()
        val bitmap = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val c = px / 2f
        paint.color = 0x44000000; canvas.drawCircle(c, c, c, paint)
        paint.color = android.graphics.Color.WHITE; canvas.drawCircle(c, c, c * 0.95f, paint)
        paint.color = color; canvas.drawCircle(c, c, c * 0.83f, paint)
        ContextCompat.getDrawable(context, GuideIcons.of(icon))?.mutate()?.let { d ->
            val r = (c * 0.52f).toInt()
            val m = c.toInt()
            d.setTint(android.graphics.Color.WHITE)
            d.setBounds(m - r, m - r, m + r, m + r)
            d.draw(canvas)
        }
        return bitmap
    }
}
