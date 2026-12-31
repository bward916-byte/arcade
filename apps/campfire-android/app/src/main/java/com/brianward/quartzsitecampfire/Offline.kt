package com.brianward.quartzsitecampfire

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import okhttp3.HttpUrl.Companion.toHttpUrl
import okhttp3.Interceptor
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.ResponseBody.Companion.toResponseBody
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.TimeUnit
import kotlin.math.PI
import kotlin.math.atan
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.ln
import kotlin.math.pow
import kotlin.math.sin
import kotlin.math.sinh
import kotlin.math.tan

// A base map kept on the phone for when there is no signal: USGS topographic squares (public domain) for the area around town.
object OfflineMap {
    private const val REACH = 0.45               // degrees each way: about a 60-mile square
    private val zooms = 8..14                    // out to trail level
    const val ONLINE = "https://basemap.nationalmap.gov/arcgis/rest/services/USGSTopo/MapServer/tile/{z}/{y}/{x}"

    var done by mutableIntStateOf(0)
        private set
    var total by mutableIntStateOf(0)
        private set
    var running by mutableStateOf(false)
        private set
    var saved by mutableStateOf(false)
        private set
    lateinit var folder: File
        private set
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var job: Job? = null
    private val web = OkHttpClient.Builder().connectTimeout(20, TimeUnit.SECONDS).readTimeout(30, TimeUnit.SECONDS).build()

    fun prepare(context: Context) {
        folder = File(context.filesDir, "tiles").apply { mkdirs() }
        saved = File(folder, "complete").exists()
    }
    private class Square(val z: Int, val x: Int, val y: Int)
    private fun file(t: Square) = File(folder, "${t.z}-${t.x}-${t.y}.png")
    private fun column(lon: Double, z: Int) = floor((lon + 180) / 360 * 2.0.pow(z)).toInt()
    private fun row(lat: Double, z: Int): Int { val r = lat * PI / 180; return floor((1 - ln(tan(r) + 1 / cos(r)) / PI) / 2 * 2.0.pow(z)).toInt() }
    private fun wanted() = zooms.flatMap { z ->
        (column(Town.LON - REACH, z)..column(Town.LON + REACH, z)).flatMap { x -> (row(Town.LAT + REACH, z)..row(Town.LAT - REACH, z)).map { y -> Square(z, x, y) } }
    }

    private fun get(t: Square) = runCatching {
        web.newCall(Request.Builder().url(ONLINE.replace("{z}", "${t.z}").replace("{y}", "${t.y}").replace("{x}", "${t.x}")).build()).execute().use { r ->
            val data = r.body?.bytes()
            if (r.isSuccessful && data != null && data.size > 100) file(t).writeBytes(data)
        }
    }

    // Fetches what is missing, eight squares at a time. Safe to stop and start again: it carries on where it left off.
    fun download() {
        if (running) return
        running = true
        job = scope.launch {
            val all = withContext(Dispatchers.IO) { wanted() }
            val missing = withContext(Dispatchers.IO) { all.filter { !file(it).exists() } }
            total = all.size
            done = all.size - missing.size
            for (some in missing.chunked(8)) {
                if (!isActive) break
                withContext(Dispatchers.IO) { some.map { async { get(it) } }.awaitAll() }
                done += some.size
            }
            val left = withContext(Dispatchers.IO) { all.count { !file(it).exists() } }
            if (left * 50 < all.size) { File(folder, "complete").writeText("1"); saved = true }     // 98 percent counts as saved
        }.also { it.invokeOnCompletion { running = false } }
    }
    fun cancel() { job?.cancel() }
    fun delete() { job?.cancel(); saved = false; done = 0; scope.launch(Dispatchers.IO) { folder.listFiles()?.forEach { it.delete() } } }
}

// BLM's national map of who manages the land comes as picture squares. Ground the app's own layers already colour is rubbed out
// of each square, so nothing is coloured twice.
object NationalLand {
    val kinds = setOf("blm", "crit", "trust", "refuge", "mil")
    fun tiles(land: Set<String>) = "https://gis.blm.gov/arcgis/rest/services/lands/BLM_Natl_SMA_Cached_without_PriUnk/MapServer/tile/{z}/{y}/{x}?cut=" + land.filter { it in kinds }.sorted().joinToString("-")

    fun client(): OkHttpClient = OkHttpClient.Builder().addInterceptor(Cutter).build()

    private object Cutter : Interceptor {
        override fun intercept(chain: Interceptor.Chain): Response {
            val url = chain.request().url
            if (url.host != "gis.blm.gov" || url.queryParameter("cut") == null) return chain.proceed(chain.request())
            val out = chain.proceed(chain.request().newBuilder().url(url.toString().substringBefore('?').toHttpUrl()).build())
            val cut = url.queryParameter("cut").orEmpty().split('-').filter { it.isNotEmpty() }.toSet()
            val body = out.body ?: return out
            if (!out.isSuccessful) return out
            val raw = body.bytes()
            val p = url.pathSegments.takeLast(3).mapNotNull { it.toIntOrNull() }
            val made = if (cut.isEmpty() || p.size != 3) raw else runCatching { rub(raw, cut, p[0], p[2], p[1]) }.getOrDefault(raw)
            return out.newBuilder().removeHeader("Content-Length").body(made.toResponseBody(body.contentType())).build()
        }
    }

    private fun rub(raw: ByteArray, cut: Set<String>, z: Int, x: Int, y: Int): ByteArray {
        val land = MapKit.landMap ?: return raw
        val n = 2.0.pow(z)
        val west = x / n * 360 - 180; val east = (x + 1) / n * 360 - 180
        fun lat(row: Double) = atan(sinh(PI * (1 - 2 * row / n))) * 180 / PI
        val north = lat(y.toDouble()); val south = lat(y + 1.0)
        val shapes = land.shapes.filter { it.id in cut && it.part != "edge" && it.touches(south, north, west, east) }
        if (shapes.isEmpty()) return raw
        val whole = BitmapFactory.decodeByteArray(raw, 0, raw.size) ?: return raw
        val side = 512
        val bitmap = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        canvas.drawBitmap(whole, null, android.graphics.Rect(0, 0, side, side), Paint(Paint.FILTER_BITMAP_FLAG))
        val rubber = Paint(Paint.ANTI_ALIAS_FLAG).apply { xfermode = PorterDuffXfermode(PorterDuff.Mode.CLEAR); style = Paint.Style.FILL_AND_STROKE; strokeWidth = 4f; strokeJoin = Paint.Join.ROUND }
        for (s in shapes) {
            val path = Path().apply { fillType = Path.FillType.EVEN_ODD }
            for (r in s.rings) {
                for (i in r.indices step 2) {
                    val sn = sin(r[i + 1] * PI / 180)
                    val px = (((r[i] + 180) / 360 * n - x) * side).toFloat(); val py = (((0.5 - ln((1 + sn) / (1 - sn)) / (4 * PI)) * n - y) * side).toFloat()
                    if (i == 0) path.moveTo(px, py) else path.lineTo(px, py)
                }
                path.close()
            }
            canvas.drawPath(path, rubber)
        }
        return ByteArrayOutputStream().also { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }.toByteArray()
    }
}
