package com.brianward.quartzsitecampfire

import android.content.Context
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.roundToInt

// Who manages the ground. The shapes come from the site's bounds.json; a copy ships inside the app so they work with no signal.
class LandLayer(val id: String, val name: String, val color: Int, val fill: Float, val dashed: Boolean, val about: String)

val landLayers = listOf(
    LandLayer("blm", "BLM land", 0xFFB58900.toInt(), 0.26f, false, "Public land run by the Bureau of Land Management. Camping is generally allowed for up to 14 days unless posted closed."),
    LandLayer("free", "Free 14-day camping areas", 0xFFC2571A.toInt(), 0.18f, false, "BLM's named free camping areas. Stay up to 14 days in any 28, then move on."),
    LandLayer("ltva", "La Posa long-term area (permit)", 0xFF0F766E.toInt(), 0.2f, false, "Long Term Visitor Areas. A paid permit lets you stay the season and covers water, dump and trash where offered."),
    LandLayer("crit", "CRIT reservation", 0xFF9C36B5.toInt(), 0.14f, true, "Colorado River Indian Tribes land. Tribal rules and permits apply; it is not BLM land."),
    LandLayer("trust", "State trust land (permit)", 0xFFE03131.toInt(), 0.22f, false, "Arizona State Trust land, not BLM. You need a recreation permit from the State Land Department to camp or ride here: $15 a year for one person, $20 for a family. Camping is limited to 14 days a year."),
    LandLayer("town", "Quartzsite town limits", 0xFF374151.toInt(), 0.05f, true, "The town boundary. Inside it, town rules on camping and parking apply."),
    LandLayer("refuge", "Wildlife refuges (Kofa)", 0xFF2F9E44.toInt(), 0.16f, false, "National wildlife refuge, with its own rules on camping, vehicles and collecting."),
    LandLayer("mil", "Military land, no entry", 0xFFB91C1C.toInt(), 0.14f, true, "Military ranges. Closed to the public; do not cross the boundary."),
    LandLayer("state", "Arizona / California line", 0xFF111827.toInt(), 0f, true, "Where Arizona ends. Land rules and this map's coverage change across the river."))

// The answer to "Am I on BLM land?" onBlm is null when the map cannot say.
data class LandAnswer(val onBlm: Boolean?, val words: String)

typealias Ring = DoubleArray        // longitude, latitude, longitude, latitude…

class LandShape(val id: String, val name: String, val rings: List<Ring>, val part: String) {
    private val box: DoubleArray = rings[0].let { r ->
        val b = doubleArrayOf(180.0, 90.0, -180.0, -90.0)
        for (i in r.indices step 2) { b[0] = minOf(b[0], r[i]); b[1] = minOf(b[1], r[i + 1]); b[2] = maxOf(b[2], r[i]); b[3] = maxOf(b[3], r[i + 1]) }
        b
    }
    fun touches(south: Double, north: Double, west: Double, east: Double) = box[2] >= west && box[0] <= east && box[3] >= south && box[1] <= north
    fun has(lat: Double, lon: Double) = lon >= box[0] && lat >= box[1] && lon <= box[2] && lat <= box[3] && inside(lat, lon, rings[0]) && rings.drop(1).none { inside(lat, lon, it) }

    companion object {
        fun inside(y: Double, x: Double, r: Ring): Boolean {
            var hit = false
            var j = r.size - 2
            for (i in r.indices step 2) {
                val xi = r[i]; val yi = r[i + 1]; val xj = r[j]; val yj = r[j + 1]
                if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) hit = !hit
                j = i
            }
            return hit
        }
    }
}

// The lines arrive packed in Google's encoded-polyline form; this unpacks one.
fun unpack(text: String): Ring {
    val out = ArrayList<Double>()
    var i = 0; var lat = 0; var lon = 0
    fun next(): Int {
        var result = 0; var shift = 0
        while (i < text.length) {
            val b = text[i++].code - 63
            result = result or ((b and 31) shl shift)
            shift += 5
            if (b < 32) break
        }
        return if (result and 1 != 0) (result shr 1).inv() else result shr 1
    }
    while (i < text.length) { lat += next(); lon += next(); out.add(lon / 1e5); out.add(lat / 1e5) }
    return out.toDoubleArray()
}

class LandMap(val shapes: List<LandShape>, val lines: List<Pair<String, Ring>>) {
    private val whole = shapes.filter { it.part != "fill" }
    private fun areas(lat: Double, lon: Double): Map<String, String> {
        val hit = LinkedHashMap<String, String>()
        for (s in whole) if (s.id !in hit && s.has(lat, lon)) hit[s.id] = s.name
        return hit
    }

    // What a tapped place is, from the app's own boundaries. Null when it is in none of them.
    fun describe(lat: Double, lon: Double): String? {
        val a = areas(lat, lon)
        for (id in listOf("ltva", "free", "trust", "crit", "refuge", "mil", "town", "blm")) {
            val name = a[id] ?: continue
            val layer = landLayers.first { it.id == id }
            return (if (name.isEmpty() || id == "blm") layer.name else name) + ". " + layer.about + if (id != "crit" && "crit" in a) " $TRIBAL" else ""
        }
        return null
    }

    // Outside the boundaries saved in the app: the national land record has to be asked instead.
    fun beyond(lat: Double, lon: Double) = outside(lat, lon) && areas(lat, lon).isEmpty()
    private fun outside(lat: Double, lon: Double) = lat < Town.SOUTH || lat > Town.NORTH || lon < Town.WEST || lon > Town.EAST

    // The same wording as the website.
    fun answer(lat: Double, lon: Double, accuracy: Double): LandAnswer {
        val a = areas(lat, lon)
        val near = if (accuracy > 60) " Your phone is only sure of your position to about ${(accuracy * 3.28 / 10).roundToInt() * 10} feet." else ""
        fun named(key: String, other: String) = a[key].orEmpty().ifEmpty { other }
        val no = "No. You are not on BLM land."
        return when {
            "ltva" in a -> LandAnswer(true, "Yes. You are in the ${named("ltva", "permit")} long-term area, on BLM land. A permit is needed to camp here.$near")
            "free" in a -> LandAnswer(true, "Yes. You are on BLM land, in the ${named("free", "free")} 14-day camping area. Camping is free for up to 14 days in any 28.$near")
            "blm" in a -> LandAnswer(true, "Yes. You are on BLM land. Camping is generally allowed for up to 14 days unless the area is posted closed.$near")
            "trust" in a -> LandAnswer(false, "$no This is Arizona State Trust land. Camping or riding here needs a state recreation permit: $15 a year for one person, $20 for a family, up to 14 days of camping a year." + (if ("crit" in a) " $TRIBAL" else "") + near)
            "crit" in a -> LandAnswer(false, "$no This is the Colorado River Indian Tribes reservation; tribal rules and permits apply.$near")
            "mil" in a -> LandAnswer(false, "$no This is ${named("mil", "a military range")}. Do not camp here.$near")
            "refuge" in a -> LandAnswer(false, "$no This is a national wildlife refuge, with its own rules.$near")
            "town" in a -> LandAnswer(false, "$no You are inside Quartzsite town limits.$near")
            outside(lat, lon) -> LandAnswer(null, "You are outside the area this map covers, so it cannot say whose land you are on.")
            else -> LandAnswer(false, "$no That is as far as this map knows. It is likely private land. The map covers the Arizona side only.$near")
        }
    }

    // The shapes as map data: one feature each, marked with its layer and whether it is the edge, the fill or both.
    fun geoJson(): String {
        val sb = StringBuilder("{\"type\":\"FeatureCollection\",\"features\":[")
        var first = true
        fun ring(r: Ring) { sb.append('['); for (i in r.indices step 2) { if (i > 0) sb.append(','); sb.append('[').append(r[i]).append(',').append(r[i + 1]).append(']') }; sb.append(']') }
        fun open(id: String, part: String, kind: String) { if (!first) sb.append(','); first = false; sb.append("{\"type\":\"Feature\",\"properties\":{\"k\":\"$id\",\"part\":\"$part\"},\"geometry\":{\"type\":\"$kind\",\"coordinates\":") }
        for (s in shapes) { open(s.id, s.part, "Polygon"); sb.append('['); s.rings.forEachIndexed { i, r -> if (i > 0) sb.append(','); ring(if (r[0] == r[r.size - 2] && r[1] == r[r.size - 1]) r else r + doubleArrayOf(r[0], r[1])) }; sb.append("]}}") }
        for ((id, r) in lines) { open(id, "edge", "LineString"); ring(r); sb.append("}}") }
        return sb.append("]}").toString()
    }

    companion object {
        private const val TRIBAL = "It is also inside a reservation boundary, so ask the tribe before you camp or ride here."

        // bounds is the area around town; statewide trust land, when given, takes the place of the few squares in it.
        fun read(bounds: String, trust: String?): LandMap? = runCatching {
            val shapes = ArrayList<LandShape>(); val lines = ArrayList<Pair<String, Ring>>()
            fun rings(poly: JSONArray) = poly.strings().map { unpack(it) }.filter { it.size > 5 }
            val state = trust?.let { t -> JSONObject(t).optJSONArray("p").arrays().map { rings(it) }.filter { it.isNotEmpty() }.map { LandShape("trust", "", it, "both") } }.orEmpty()
            for (layer in JSONObject(bounds).objects("layers")) {
                val id = layer.str("id")
                if (id == "trust" && state.isNotEmpty()) continue
                for (area in layer.objects("areas")) {
                    for (l in area.strings("l")) lines.add(id to unpack(l))
                    // Inside a reservation boundary some squares are state, BLM or refuge land. "f" is the boundary without them.
                    val inner = area.optJSONArray("f").arrays()
                    for ((part, polys) in listOf((if (inner.isEmpty()) "both" else "edge") to area.optJSONArray("p").arrays(), "fill" to inner))
                        for (poly in polys) rings(poly).takeIf { it.isNotEmpty() }?.let { shapes.add(LandShape(id, area.str("n"), it, part)) }
                }
            }
            if (shapes.none { it.id == "blm" }) null else LandMap(shapes + state, lines)
        }.getOrNull()

        suspend fun load(context: Context): LandMap? = withContext(Dispatchers.Default) {
            val trust = Site.packed(context, "trust-az.json")
            Site.packed(context, "bounds.json")?.let { read(it, trust) }
        }
        suspend fun fresh(context: Context): LandMap? = withContext(Dispatchers.Default) {
            val trust = Site.packed(context, "trust-az.json")
            Site.kept(context, "bounds.json")?.let { read(it, trust) }
        }
    }
}

// Who owns a spot on the map, from the BLM's national land-status map. Needs a signal.
object LandOwner {
    private val names = mapOf("BLM" to "BLM land (Bureau of Land Management).", "PVT" to "Private land.", "ST" to "State trust land.", "BIA" to "Tribal land (Bureau of Indian Affairs).", "FWS" to "National wildlife refuge (US Fish and Wildlife Service).",
        "DOD" to "Military land (Department of Defense).", "USFS" to "National forest (US Forest Service).", "NPS" to "National Park Service land.", "BOR" to "Bureau of Reclamation land.", "USBR" to "Bureau of Reclamation land.", "LG" to "Local government land.",
        "DOE" to "Department of Energy land.", "OTHFE" to "Other federal land.", "UND" to "Owner not recorded.", "ARMY" to "Military land (US Army).", "USAF" to "Military land (US Air Force).", "NAVY" to "Military land (US Navy and Marine Corps).",
        "USMC" to "Military land (US Marine Corps).", "USACE" to "Army Corps of Engineers land.", "USCG" to "Coast Guard land.", "FAA" to "Federal Aviation Administration land.", "BOP" to "Federal prison land.", "USDA" to "Department of Agriculture land.")
    private val military = setOf("DOD", "ARMY", "USAF", "NAVY", "USMC")
    private val notes = mapOf("BLM" to "Camping is generally allowed for up to 14 days unless the area is posted closed.", "PVT" to "No camping without the owner's permission.",
        "ST" to "Not BLM land. In Arizona you need a State Land Department recreation permit to camp or ride here: $15 a year for one person, $20 for a family. Up to 14 days of camping a year.", "BIA" to "Tribal rules and permits apply.",
        "FWS" to "The refuge has its own camping rules.", "DOD" to "Stay out unless you have a permit from the range or it is posted open. No camping.")

    // The record gives each branch its own code and no name, so the two big ranges here are named from where they are.
    private fun range(code: String, y: Double, x: Double) = when {
        code == "ARMY" && y > 32.7 && y < 33.6 && x > -114.7 && x < -113.6 -> "Yuma Proving Ground (US Army)."
        code == "USAF" && y < 32.95 && x > -114.6 && x < -112.3 -> "Barry M. Goldwater Range (military)."
        else -> null
    }

    suspend fun at(lat: Double, lon: Double): LandAnswer? = runCatching {
        val o = JSONObject(Site.fetch("https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/1/query?f=json&geometry=$lon,$lat&geometryType=esriGeometryPoint&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=ADMIN_AGENCY_CODE,ADMIN_UNIT_NAME&returnGeometry=false", wait = 12000))
        val a = o.objects("features").firstOrNull()?.optJSONObject("attributes") ?: return null
        val code = a.str("ADMIN_AGENCY_CODE").ifEmpty { "UND" }
        val name = range(code, lat, lon) ?: names[code] ?: a.str("ADMIN_UNIT_NAME").let { if (it.isEmpty()) "Other government land." else "$it." }
        LandAnswer(code == "BLM", listOf(name, notes[if (code in military) "DOD" else code] ?: "").filter { it.isNotEmpty() }.joinToString(" "))
    }.getOrNull()
}
