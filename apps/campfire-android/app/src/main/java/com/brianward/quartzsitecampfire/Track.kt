package com.brianward.quartzsitecampfire

import android.content.Context
import android.net.Uri
import android.util.Xml
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.content.FileProvider
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import org.xmlpull.v1.XmlPullParser
import java.io.File
import java.io.InputStream
import java.time.Instant
import java.time.OffsetDateTime
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.time.temporal.ChronoUnit
import java.util.Locale
import java.util.UUID
import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.sin
import kotlin.math.sqrt

// Metres between two places.
fun gap(aLat: Double, aLon: Double, bLat: Double, bLon: Double): Double {
    val dLat = Math.toRadians(bLat - aLat); val dLon = Math.toRadians(bLon - aLon)
    val h = sin(dLat / 2).pow(2) + cos(Math.toRadians(aLat)) * cos(Math.toRadians(bLat)) * sin(dLon / 2).pow(2)
    return 2 * 6_371_008.8 * asin(min(1.0, sqrt(h)))
}
fun two(v: Double, places: Int = 2): String = String.format(Locale.US, "%.${places}f", v)
fun trackClock(total: Long): String = if (total >= 3600) String.format(Locale.US, "%d:%02d:%02d", total / 3600, total % 3600 / 60, total % 60) else String.format(Locale.US, "%d:%02d", total / 60, total % 60)

// A spot marked along a track: a gate, a camp, a turn worth remembering.
data class TrackMark(val id: String, val lat: Double, val lon: Double, val name: String, val t: Double, val photo: String? = null)

// One recorded track. It is written exactly the way the iPhone app and the website write it, so an account can hold tracks
// from both kinds of phone. Dates count seconds from January 1, 2001, as the iPhone does; points and marks count from 1970.
data class SavedTrack(val id: String, val date: Double, val meters: Double, val seconds: Double, val pts: List<DoubleArray>, val marks: List<TrackMark> = emptyList(),
                      val maxMph: Double? = null, val climb: Double? = null, val title: String? = null, val edited: Double? = null, val breaks: List<Int> = emptyList()) {
    override fun equals(other: Any?) = other is SavedTrack && other.id == id && other.title == title && other.edited == edited
    override fun hashCode() = id.hashCode()

    val key get() = id.lowercase()
    val miles get() = meters / 1609.344
    val clock get() = trackClock(seconds.toLong())
    val name get() = title?.takeIf { it.isNotEmpty() } ?: started("MMM d, h:mm a")
    fun started(pattern: String): String = Instant.ofEpochMilli(((date + EPOCH) * 1000).toLong()).atZone(ZoneId.systemDefault()).format(DateTimeFormatter.ofPattern(pattern, Locale.US))

    // A speed band, 0 to 3, for each point, evened out over a few points so one jumpy reading does not speckle the line.
    // Empty when the track has no times to work from.
    val speedBands: List<Int> by lazy {
        if (pts.size < 2 || pts.any { it.size < 4 } || pts.last()[3] <= pts.first()[3]) emptyList() else {
            val mph = DoubleArray(pts.size)
            for (i in 1 until pts.size) {
                val s = pts[i][3] - pts[i - 1][3]
                mph[i] = if (s > 0) min(120.0, gap(pts[i][0], pts[i][1], pts[i - 1][0], pts[i - 1][1]) / s * 2.23694) else 0.0
            }
            pts.indices.map { i ->
                val from = maxOf(1, i - 2); val to = min(mph.size - 1, maxOf(1, i + 2))
                val speed = (from..to).sumOf { mph[it] } / (to - from + 1)
                if (speed < 10) 0 else if (speed < 20) 1 else if (speed < 35) 2 else 3
            }
        }
    }

    fun json(): JSONObject = JSONObject().put("id", id.uppercase()).put("date", date).put("meters", meters).put("seconds", seconds).put("pts", JSONArray().also { a -> for (p in pts) a.put(JSONArray().also { q -> p.forEach { q.put(it) } }) }).also { o ->
        if (marks.isNotEmpty()) o.put("marks", JSONArray().also { a -> for (m in marks) a.put(JSONObject().put("id", m.id.uppercase()).put("lat", m.lat).put("lon", m.lon).put("name", m.name).put("t", m.t).also { if (m.photo != null) it.put("photo", m.photo) }) })
        if (maxMph != null) o.put("maxMph", maxMph)
        if (climb != null) o.put("climb", climb)
        if (title != null) o.put("title", title)
        if (edited != null) o.put("edited", edited)
        if (breaks.isNotEmpty()) o.put("breaks", JSONArray(breaks))
    }

    companion object {
        const val EPOCH = 978_307_200.0
        fun now() = System.currentTimeMillis() / 1000.0 - EPOCH
        private fun JSONObject.number(key: String): Double? = if (has(key) && !isNull(key)) optDouble(key).takeIf { !it.isNaN() } else null
        fun marks(o: JSONObject) = o.objects("marks").map { TrackMark(it.str("id"), it.optDouble("lat"), it.optDouble("lon"), it.str("name"), it.optDouble("t", 0.0), it.str("photo").ifEmpty { null }) }
        fun read(o: JSONObject) = SavedTrack(o.str("id"), o.optDouble("date", 0.0), o.optDouble("meters", 0.0), o.optDouble("seconds", 0.0),
            o.optJSONArray("pts").arrays().map { a -> DoubleArray(a.length()) { a.optDouble(it, 0.0) } }.filter { it.size > 1 }, marks(o),
            o.number("maxMph"), o.number("climb"), o.str("title").ifEmpty { null }, o.number("edited"), o.optJSONArray("breaks").numbers().map { it.toInt() })
    }
}

// The tracks saved on this phone.
object Shelf {
    val tracks = mutableStateListOf<SavedTrack>()
    var shown by mutableStateOf<SavedTrack?>(null)       // the one drawn on the map
    private var loaded = false
    private lateinit var folder: File
    lateinit var photos: File
        private set

    fun prepare(context: Context) {
        folder = File(context.filesDir, "routes").apply { mkdirs() }
        photos = File(folder, "photos").apply { mkdirs() }
    }
    val draft get() = File(folder, "draft.json")
    private fun file(id: String) = File(folder, id.lowercase() + ".json")
    fun write(track: SavedTrack) { runCatching { file(track.id).writeText(track.json().toString()) } }

    suspend fun load() {
        if (loaded) return
        loaded = true
        val found = withContext(Dispatchers.IO) {
            // A recording that was cut short (the phone was turned off before Stop) is kept as a track.
            if (!Recorder.recording && draft.exists()) {
                runCatching { SavedTrack.read(JSONObject(draft.readText())) }.getOrNull()?.takeIf { it.pts.size > 1 }?.let { write(it) }
                draft.delete()
            }
            folder.listFiles { f -> f.extension == "json" && f.name != "draft.json" }.orEmpty().mapNotNull { f -> runCatching { SavedTrack.read(JSONObject(f.readText())) }.getOrNull() }
        }
        tracks.clear()
        tracks.addAll(found.sortedByDescending { it.date })
    }
    fun save(track: SavedTrack) {
        write(track)
        tracks.removeAll { it.key == track.key }       // a continued track replaces its earlier self
        tracks.add(track)
        tracks.sortByDescending { it.date }
        if (shown?.key == track.key) shown = track
    }
    fun delete(track: SavedTrack) {
        file(track.id).delete()
        for (m in track.marks) m.photo?.let { File(photos, it).delete() }
        tracks.removeAll { it.key == track.key }
        if (shown?.key == track.key) shown = null
    }
}

// GPX is the common format for tracks: onX, Gaia GPS, Google Earth and most GPS units open it.
object Gpx {
    private fun safe(s: String) = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    private fun stamp(t: Double) = Instant.ofEpochMilli((t * 1000).toLong()).truncatedTo(ChronoUnit.SECONDS).toString()

    fun write(tracks: List<SavedTrack>): String {
        val sb = StringBuilder("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<gpx version=\"1.1\" creator=\"Campfire\" xmlns=\"http://www.topografix.com/GPX/1/1\">\n")
        for (m in tracks.flatMap { it.marks }) sb.append("<wpt lat=\"${two(m.lat, 6)}\" lon=\"${two(m.lon, 6)}\"><name>${safe(m.name)}</name><time>${stamp(m.t)}</time></wpt>\n")
        for (t in tracks) {
            sb.append("<trk><name>${safe(t.name)}</name><trkseg>\n")
            val cuts = t.breaks.toSet()
            t.pts.forEachIndexed { i, p ->
                // A pause ends one stretch and starts the next, so no other app draws a straight line across it.
                if (i > 0 && i in cuts) sb.append("</trkseg><trkseg>\n")
                if (p.size > 3) sb.append("<trkpt lat=\"${two(p[0], 6)}\" lon=\"${two(p[1], 6)}\"><ele>${two(p[2], 1)}</ele><time>${stamp(p[3])}</time></trkpt>\n")
            }
            sb.append("</trkseg></trk>\n")
        }
        return sb.append("</gpx>\n").toString()
    }

    // The file, ready to hand to another app.
    fun file(context: Context, tracks: List<SavedTrack>, name: String): Uri {
        val clean = name.replace(Regex("[^\\p{L}\\p{N} ._-]"), " ").trim().take(60).ifEmpty { "Campfire track" }
        val out = File(File(context.cacheDir, "share").apply { mkdirs() }, "$clean.gpx")
        out.writeText(write(tracks))
        return FileProvider.getUriForFile(context, context.packageName + ".files", out)
    }

    // A file can hold one track or a whole backup of them.
    fun read(input: InputStream): List<SavedTrack> {
        val x = Xml.newPullParser()
        x.setFeature(XmlPullParser.FEATURE_PROCESS_NAMESPACES, false)
        x.setInput(input, null)
        class Raw(val pts: List<DoubleArray>, val cuts: List<Int>, val name: String)
        val raws = ArrayList<Raw>(); val marks = ArrayList<TrackMark>()
        var pts = ArrayList<DoubleArray>(); var cuts = ArrayList<Int>(); var name = ""; var text = ""; var inTrack = false
        var cur: DoubleArray? = null; var mark: TrackMark? = null
        fun time(s: String) = runCatching { OffsetDateTime.parse(s).toInstant().toEpochMilli() / 1000.0 }.getOrDefault(0.0)
        fun end() { if (pts.size > 1) raws.add(Raw(pts, cuts, name)); pts = ArrayList(); cuts = ArrayList(); name = ""; inTrack = false }
        fun place() = (x.getAttributeValue(null, "lat")?.toDoubleOrNull() ?: 0.0) to (x.getAttributeValue(null, "lon")?.toDoubleOrNull() ?: 0.0)
        while (x.next() != XmlPullParser.END_DOCUMENT) when (x.eventType) {
            XmlPullParser.START_TAG -> {
                text = ""
                when (x.name.substringAfter(':')) {
                    "trk", "rte" -> { inTrack = true; name = "" }
                    "trkseg" -> if (pts.isNotEmpty()) cuts.add(pts.size)
                    "trkpt", "rtept" -> place().let { cur = doubleArrayOf(it.first, it.second, 0.0, 0.0) }
                    "wpt" -> place().let { mark = TrackMark(UUID.randomUUID().toString(), it.first, it.second, "Mark", 0.0) }
                }
            }
            XmlPullParser.TEXT -> text += x.text
            XmlPullParser.END_TAG -> {
                val v = text.trim(); val tag = x.name.substringAfter(':'); val c = cur; val m = mark
                when {
                    tag == "trk" || tag == "rte" -> end()
                    m != null -> when (tag) { "name" -> if (v.isNotEmpty()) mark = m.copy(name = v); "time" -> mark = m.copy(t = time(v)); "wpt" -> { marks.add(m); mark = null } }
                    c != null -> when (tag) { "ele" -> c[2] = v.toDoubleOrNull() ?: 0.0; "time" -> c[3] = time(v); "trkpt", "rtept" -> { pts.add(c); cur = null } }
                    inTrack && tag == "name" -> name = v
                }
            }
        }
        end()
        val dated = Regex("^[A-Z][a-z]{2} \\d{1,2}, \\d{1,2}:\\d{2}\\s[AP]M$")
        val made = raws.map { r ->
            val skip = r.cuts.toSet()
            var meters = 0.0
            for (i in 1 until r.pts.size) if (i !in skip) meters += gap(r.pts[i - 1][0], r.pts[i - 1][1], r.pts[i][0], r.pts[i][1])
            val first = r.pts.first()[3]; val last = r.pts.last()[3]
            SavedTrack(UUID.randomUUID().toString(), if (first > 0) first - SavedTrack.EPOCH else SavedTrack.now(), meters, maxOf(0.0, last - first), r.pts,
                title = r.name.takeIf { it.isNotEmpty() && !it.startsWith("Track ") && !dated.matches(it) }, breaks = r.cuts)
        }.toMutableList()
        // Each mark goes back to the track that was being recorded at its time; otherwise to the first.
        if (made.isNotEmpty()) for (m in marks) {
            val home = made.indexOfFirst { it.pts.first()[3] <= m.t && m.t <= it.pts.last()[3] }.coerceAtLeast(0)
            made[home] = made[home].copy(marks = made[home].marks + m)
        }
        return made
    }
}
