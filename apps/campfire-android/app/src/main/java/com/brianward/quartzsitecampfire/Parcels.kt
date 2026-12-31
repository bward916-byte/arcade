package com.brianward.quartzsitecampfire

import android.content.Context
import android.net.Uri
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountBalance
import androidx.compose.material.icons.filled.Close
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.Locale
import kotlin.math.floor

// Property lines in La Paz County: each parcel's outline, its number and its street address. No owner names.
class Parcel(val id: String, val addresses: List<String>, val shapes: List<LandShape>) {
    val title get() = addresses.firstOrNull() ?: "No street address on record"
    val more get() = when {
        addresses.size < 2 -> ""
        addresses.size > 6 -> "${addresses.size} addresses on this parcel, including " + addresses.subList(1, 5).joinToString("; ") + "."
        else -> "Also: " + addresses.drop(1).joinToString("; ")
    }
    // The county's own map viewer, opened on this parcel.
    val countyMap get() = "https://experience.arcgis.com/experience/581c93d5bfba4514a3449a79d63b1ad7/#data_s=where:d76d6862528741c6ad7d63cd4bc56807-19e47a37516-layer-208-19e46f4df39-layer-3:ParcelNumber%3D%27" +
        id.filter { it.isLetterOrDigit() } + "%27&zoom_to_selection=true"
    fun has(lat: Double, lon: Double) = shapes.any { it.has(lat, lon) }
}

// The lines come from the site in small squares, fetched only when the map is zoomed in close, and are kept on the phone for a month.
object Parcels {
    private const val CLOSE = 0.025              // degrees across the map
    var on by mutableStateOf(true)
        private set
    var json by mutableStateOf<String?>(null)
        private set
    var picked by mutableStateOf<Parcel?>(null)
    var failed by mutableStateOf(false)
        private set
    private var step = 0.05
    private var have = emptySet<String>()
    private val cells = HashMap<String, List<Parcel>>()
    private val loading = HashSet<String>()
    private var key = ""
    private var view: DoubleArray? = null        // south, north, west, east
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private lateinit var app: Context

    fun prepare(context: Context) { app = context.applicationContext; on = Memory["parcels"] != "off" }
    fun turn(now: Boolean) { on = now; Memory["parcels"] = if (now) "on" else "off"; if (!now) picked = null; refresh() }
    fun moved(south: Double, north: Double, west: Double, east: Double) { view = doubleArrayOf(south, north, west, east); refresh() }
    private fun far() = view?.let { it[3] - it[2] > CLOSE } ?: true

    private fun show(want: List<String>) {
        val ready = want.filter { it in cells }
        val now = ready.joinToString(",")
        if (now == key) return
        key = now
        val parcels = ready.flatMap { cells[it].orEmpty() }
        scope.launch { val made = withContext(Dispatchers.Default) { if (parcels.isEmpty()) null else LandMap(parcels.flatMap { it.shapes }, emptyList()).geoJson() }; if (key == now) json = made }
    }
    private fun refresh() {
        val v = view
        if (!on || v == null || far()) { show(emptyList()); return }
        if (have.isEmpty()) { index(); return }
        val want = ArrayList<String>()
        for (i in floor(v[0] / step).toInt()..floor(v[1] / step).toInt()) for (j in floor(v[2] / step).toInt()..floor(v[3] / step).toInt()) if ("${i}_$j" in have) want.add("${i}_$j")
        show(want)
        for (name in want) if (name !in cells && loading.add(name)) scope.launch {
            val got = file(name)?.let { withContext(Dispatchers.Default) { runCatching { parse(it) }.getOrNull() } }
            loading.remove(name)
            if (got == null) failed = true else { cells[name] = got; failed = false; refresh() }
        }
    }
    private fun index() {
        if (!loading.add("index")) return
        scope.launch {
            val o = file("index")?.let { runCatching { JSONObject(it) }.getOrNull() }
            loading.remove("index")
            val list = o?.strings("cells").orEmpty()
            if (o == null || list.isEmpty()) { failed = true; return@launch }
            step = o.optDouble("step", step)
            have = list.toSet()
            failed = false
            refresh()
        }
    }
    fun at(lat: Double, lon: Double): Parcel? = if (!on || far()) null else cells["${floor(lat / step).toInt()}_${floor(lon / step).toInt()}"]?.firstOrNull { it.has(lat, lon) }

    // The phone's own copy while it is under a month old, then the site, then an older copy if there is no signal.
    suspend fun file(name: String): String? {
        withContext(Dispatchers.IO) { File(app.filesDir, "parcels").mkdirs() }
        return Site.kept(app, "parcels/$name.json", 30 * 86_400_000L)
    }
    private fun parse(raw: String): List<Parcel> = JSONArray(raw).arrays().map { row ->
        val id = row.optString(0)
        Parcel(id, row.optJSONArray(2).strings(), row.optJSONArray(1).arrays().mapNotNull { s -> s.strings().map { unpack(it) }.filter { it.size > 5 }.takeIf { it.isNotEmpty() }?.let { LandShape("parcel", id, it, "both") } })
    }
}

// Acres, zoning and land type for one parcel, asked of the county's own public map service. Owners are never asked for.
object ParcelFacts {
    private suspend fun ask(layer: String, field: String, id: String, want: String): List<JSONObject>? = runCatching {
        val where = Uri.encode(field + "='" + id.filter { it.isLetterOrDigit() } + "'")
        JSONObject(Site.fetch("https://services6.arcgis.com/gIny5CoMAYD3k5X9/arcgis/rest/services/$layer/query?f=json&where=$where&outFields=$want&returnGeometry=false", wait = 12000)).optJSONArray("features").objects().mapNotNull { it.optJSONObject("attributes") }
    }.getOrNull()
    private fun kind(t: String) = when {
        t.contains("RESIDEN") -> "Residential"
        t.contains("VACANT") -> "Vacant, farm or nonprofit"
        t.contains("COMMERCIAL") || t.contains("MANUFACT") -> "Commercial or industrial"
        t.contains("RAILROAD") -> "Railroad"
        listOf("GAS", "WATER", "PIPE", "TELECOM").any { t.contains(it) } -> "Utility"
        else -> null
    }
    // Null when the county did not answer.
    suspend fun rows(id: String): List<Pair<String, String>>? = coroutineScope {
        val dd = async { ask("Parcels_Joined_AssessorDetails/FeatureServer/0", "ParcelNumber", id, "acres,Legal_Class_Description") }
        val tt = async { ask("LaPazData_gdb/FeatureServer/5", "name", id, "zoningcode,zonedefinations") }
        val cc = async { ask("ParcelJoinZoning/FeatureServer/4", "ParcelNumber", id, "ZONE") }
        val d = dd.await(); val t = tt.await(); val c = cc.await()
        if (d == null && t == null && c == null) return@coroutineScope null
        val out = ArrayList<Pair<String, String>>()
        d?.firstOrNull()?.optDouble("acres")?.takeIf { it > 0 }?.let { out.add("Acres" to two(it, if (it < 10) 2 else 1)) }
        val code = t?.firstOrNull()?.str("zoningcode").orEmpty().trim(); val name = t?.firstOrNull()?.str("zonedefinations").orEmpty().trim(); val far = c?.firstOrNull()?.str("ZONE").orEmpty().trim()
        if (code.isNotEmpty()) out.add("Zoning" to if (name.isEmpty() || name == code) code else "$name ($code)")
        else if (Regex("^[A-Za-z0-9][A-Za-z0-9 /&|-]*$").matches(far)) out.add("Zoning" to far)
        d.orEmpty().mapNotNull { kind(it.str("Legal_Class_Description")) }.distinct().takeIf { it.isNotEmpty() }?.let { out.add("Land type" to it.joinToString("; ")) }
        out
    }
}

// What a tapped parcel shows at the bottom of the map.
@Composable
fun ParcelCard(parcel: Parcel, close: () -> Unit) {
    val context = LocalContext.current
    var note by remember(parcel.id) { mutableStateOf("Getting acres and zoning…") }
    var facts by remember(parcel.id) { mutableStateOf(emptyList<Pair<String, String>>()) }
    LaunchedEffect(parcel.id) { val got = ParcelFacts.rows(parcel.id); facts = got.orEmpty(); note = if (got == null) "The county did not answer. Check your signal." else "" }
    Row {
        Column(Modifier.weight(1f)) { androidx.compose.material3.Text(parcel.title, fontSize = 17.sp, fontWeight = FontWeight.Bold); Small("La Paz County parcel " + parcel.id) }
        RoundButton(Icons.Filled.Close, "Close", size = 40.dp, onClick = close)
    }
    if (parcel.more.isNotEmpty()) Body(parcel.more)
    if (note.isNotEmpty()) Body(note, color = Look.quiet)
    for ((k, v) in facts) Row { Body(k, Modifier.width(88.dp), weight = FontWeight.SemiBold); Body(v, Modifier.weight(1f)) }
    WideButton("County details", Icons.Filled.AccountBalance) { context.openWeb(parcel.countyMap) }
    Small("Opens the county's map on this lot, after you agree to its notice. Not a survey or a legal boundary.")
}

// ---- finding an address or a place ----

class FoundPlace(val title: String, val detail: String, val lat: Double, val lon: Double, val pin: Pin? = null)

// The county's street addresses, from the US DOT National Address Database. Fetched the first time someone searches and kept on
// the phone, so it works later with no signal. The matching is the same as the website's.
object AddressBook {
    private class House(val number: String, val lat: Double, val lon: Double)
    private class Street(val name: String, val city: String, val words: List<String>, val houses: List<House>)
    var ready by mutableStateOf(false)
        private set
    var failed by mutableStateOf(false)
        private set
    private var streets = emptyList<Street>()
    private val long = mapOf("n" to "north", "s" to "south", "e" to "east", "w" to "west", "st" to "street", "ave" to "avenue", "av" to "avenue", "rd" to "road", "dr" to "drive", "ln" to "lane", "blvd" to "boulevard",
        "pl" to "place", "cir" to "circle", "ct" to "court", "hwy" to "highway", "trl" to "trail", "lp" to "loop", "wy" to "way")
    fun words(text: String): List<String> = text.lowercase().map { if (it.isLetterOrDigit() || it == '/') it else ' ' }.joinToString("").split(' ').filter { it.isNotEmpty() }.map { long[it] ?: it }

    suspend fun load() {
        if (ready) return
        failed = false
        val made = Parcels.file("addresses")?.let { raw -> withContext(Dispatchers.Default) { runCatching { read(raw) }.getOrNull() } }
        if (made.isNullOrEmpty()) failed = true else { streets = made; ready = true }
    }
    private fun read(raw: String) = JSONArray(raw).arrays().filter { it.length() == 3 }.map { row ->
        val flat = row.getJSONArray(2)
        Street(row.optString(0), row.optString(1), words(row.optString(0) + " " + row.optString(1)), (0 until flat.length() - 2 step 3).map { House(flat.optString(it), 33 + flat.optDouble(it + 1) / 1e5, -115 + flat.optDouble(it + 2) / 1e5) })
    }
    fun find(text: String): List<FoundPlace> {
        var want = words(text)
        var number = ""
        if (want.firstOrNull()?.first()?.isDigit() == true) { number = want[0]; want = want.drop(1) }
        if (number.isEmpty() && want.isEmpty()) return emptyList()
        val hits = ArrayList<Pair<Int, FoundPlace>>()
        for (s in streets) {
            if (!want.all { w -> s.words.any { it.startsWith(w) } }) continue
            for (h in s.houses) {
                if (number.isNotEmpty() && !h.number.startsWith(number)) continue
                hits.add(((if (h.number == number) 0 else if (number.isEmpty()) 3 else 2) + (if (s.city == "Quartzsite") 0 else 1)) to FoundPlace(h.number + " " + s.name, s.city, h.lat, h.lon))
                if (number.isEmpty()) break
            }
            if (hits.size > 4000) break
        }
        return hits.sortedWith(compareBy({ it.first }, { it.second.title.length })).take(8).map { it.second }
    }
}

@Composable
fun FindScreen(close: () -> Unit) {
    var text by remember { mutableStateOf(if (App.demo == "find") "575 w main" else "") }
    LaunchedEffect(Unit) { AddressBook.load() }
    val hits = remember(text, AddressBook.ready) {
        val t = text.trim()
        if (t.length < 2) emptyList() else App.guide?.pins.orEmpty().filter { it.name.contains(t, true) }.take(5).map { FoundPlace(it.name, it.list.ifEmpty { groupOf(it).name }, it.lat, it.lon, it) } + AddressBook.find(t)
    }
    fun choose(hit: FoundPlace) { MapKit.found = hit; close() }
    OverScreen("Find", close, scroll = false) {
        LazyColumn(contentPadding = PaddingValues(16.dp, 4.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item {
                TypeBox("Address or place", text, { text = it }, action = ImeAction.Go) { hits.firstOrNull()?.let { choose(it) } }
                Small("Like 575 W Main, or the name of an RV park. Addresses cover La Paz County.", Modifier.padding(top = 4.dp))
            }
            items(hits) { hit ->
                Row(Modifier.fillMaxWidth().card(12.dp).clickable(role = Role.Button) { choose(hit) }.padding(12.dp, 10.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
                    if (hit.pin != null) GuideIcon(iconOf(hit.pin), Color(groupOf(hit.pin).color), 32.dp) else GuideIcon("town", Look.primary, 32.dp)
                    Column(Modifier.weight(1f)) { Body(hit.title, weight = FontWeight.SemiBold); Small(hit.detail) }
                }
            }
            if (hits.isEmpty() && text.trim().length > 1) item { Body(if (AddressBook.failed) "The address list did not load. Check your signal." else if (AddressBook.ready) "Nothing by that name." else "Getting the address list…", color = Look.quiet) }
        }
    }
}
