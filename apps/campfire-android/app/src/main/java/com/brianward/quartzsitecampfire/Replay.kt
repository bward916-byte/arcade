package com.brianward.quartzsitecampfire

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.drag
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import kotlinx.coroutines.delay
import java.io.File
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow

// A saved track measured once for the replay: how far along each point is, and the speed and elevation there, evened out over a
// few points the same way the website does it.
class ReplayTrack(t: SavedTrack) {
    private val p = t.pts
    private val along = DoubleArray(p.size)
    private val speeds: DoubleArray?
    private val ups: DoubleArray?
    val low: Double
    val high: Double
    val stops: List<Pair<Double, TrackMark>>         // marked spots, by how far along they are, 0 to 1
    val length get() = along.lastOrNull() ?: 0.0
    val miles get() = length / 1609.344
    val timed get() = speeds != null
    val hilly get() = ups != null
    val runTime get() = (9 + miles * 0.8).coerceIn(12.0, 45.0)      // seconds

    init {
        val raw = arrayOfNulls<Double>(p.size)
        var n = 0
        for (i in 1 until p.size) {
            val d = gap(p[i][0], p[i][1], p[i - 1][0], p[i - 1][1])
            along[i] = along[i - 1] + d
            if (p[i].size > 3 && p[i - 1].size > 3) { val s = p[i][3] - p[i - 1][3]; if (s > 0 && s < 180) { raw[i] = min(120.0, d / s * 2.23694); n++ } }
        }
        fun even(i: Int, reach: Int, from: Int, value: (Int) -> Double?): Double { val a = max(from, i - reach); return (a..max(a, min(p.size - 1, i + reach))).mapNotNull { if (it < p.size) value(it) else null }.let { if (it.isEmpty()) 0.0 else it.average() } }
        val up = DoubleArray(p.size) { i -> even(i, 2, 0) { k -> p[k].getOrElse(2) { 0.0 } } * 3.28084 }
        low = up.minOrNull() ?: 0.0
        high = up.maxOrNull() ?: 0.0
        ups = if (high - low > 3) up else null
        speeds = if (p.size > 1 && n * 2 >= p.size - 1) DoubleArray(p.size) { i -> even(i, 3, 1) { raw[it] } } else null
        stops = t.marks.mapNotNull { m ->
            val i = p.indices.minByOrNull { (p[it][0] - m.lat).pow(2) + (p[it][1] - m.lon).pow(2) * 0.69 }
            if (i == null || length <= 0) null else along[i] / length to m
        }.sortedBy { it.first }
    }

    class Spot(val lat: Double, val lon: Double, val miles: Double, val mph: Double, val feet: Double)
    fun spot(f: Double): Spot {
        if (p.size < 2) return Spot(p.firstOrNull()?.get(0) ?: Town.LAT, p.firstOrNull()?.get(1) ?: Town.LON, 0.0, 0.0, 0.0)
        val d = length * f.coerceIn(0.0, 1.0)
        var a = 0; var b = p.size - 1
        while (b - a > 1) { val m = (a + b) / 2; if (along[m] <= d) a = m else b = m }
        val span = along[b] - along[a]; val k = if (span > 0) min(1.0, (d - along[a]) / span) else 0.0
        fun mix(x: Double, y: Double) = x + (y - x) * k
        return Spot(mix(p[a][0], p[b][0]), mix(p[a][1], p[b][1]), d / 1609.344, speeds?.let { mix(it[a], it[b]) } ?: 0.0, ups?.let { mix(it[a], it[b]) } ?: 0.0)
    }
}

@Composable
fun ReplayScreen(track: SavedTrack, close: () -> Unit) {
    val run = remember(track.id) { ReplayTrack(track) }
    var at by remember { mutableDoubleStateOf(0.0) }          // 0 to 1
    var playing by remember { mutableStateOf(false) }
    var showing by remember { mutableStateOf<TrackMark?>(null) }
    var satellite by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { delay(1200); playing = true }
    // Moves the replay along, frame by frame, and waits a moment at every photo and marked spot.
    LaunchedEffect(playing) {
        if (!playing) return@LaunchedEffect
        if (at >= 1) at = 0.0
        val ahead = ArrayDeque(run.stops.filter { at == 0.0 || it.first > at + 0.002 })
        var last = withFrameNanos { it }
        while (at < 1) {
            val now = withFrameNanos { it }
            at = min(1.0, at + min(0.1, (now - last) / 1e9) / run.runTime)
            last = now
            val next = ahead.firstOrNull()
            if (next != null && at >= next.first) {
                ahead.removeFirst()
                showing = next.second
                delay(if (next.second.photo == null) 1800 else 2600)
                showing = null
                last = withFrameNanos { it }
            }
        }
        playing = false
    }
    fun seek(f: Double) { playing = false; showing = null; at = f.coerceIn(0.0, 1.0) }

    Column(Modifier.fillMaxSize().background(Look.page).safeDrawingPadding()) {
        Box(Modifier.weight(1f).fillMaxWidth()) {
            ReplayMap(track, satellite, { run.spot(at).let { doubleArrayOf(it.lat, it.lon) } }) { id -> playing = false; track.marks.firstOrNull { it.id == id }?.let { showing = it } }
            Column(Modifier.align(Alignment.TopEnd).padding(12.dp), Arrangement.spacedBy(10.dp)) {
                RoundButton(Icons.Filled.Close, "Close the replay", Modifier.shadow(3.dp, CircleShape), back = Look.card, onClick = close)
                RoundButton(if (satellite) Icons.Filled.Map else Icons.Filled.Satellite, if (satellite) "Street map" else "Satellite", Modifier.shadow(3.dp, CircleShape), back = Look.card) { satellite = !satellite }
            }
            // A photo or a marked spot comes up as the replay reaches it.
            showing?.let { m ->
                Row(Modifier.align(Alignment.BottomCenter).padding(12.dp).shadow(5.dp, RoundedCornerShape(14.dp)).fillMaxWidth().card(14.dp).padding(12.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
                    if (m.photo != null) AsyncImage(File(Shelf.photos, m.photo), null, Modifier.size(120.dp, 90.dp).clip(RoundedCornerShape(10.dp)), contentScale = ContentScale.Crop) else GuideIcon("find", Color(0xFF7B3FB5))
                    Text(m.name, fontSize = 17.sp, fontWeight = FontWeight.Bold, maxLines = 3)
                }
            }
        }
        val now = run.spot(at)
        Column(Modifier.padding(16.dp), Arrangement.spacedBy(12.dp)) {
            Text(track.name, fontSize = 19.sp, fontWeight = FontWeight.Bold, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Tiles(*listOfNotNull(two(now.miles, 1) to "of ${two(run.miles, 1)} miles", if (run.timed) two(now.mph, 0) to "mph" else null, if (run.hilly) two(now.feet, 0) to "feet up" else null).toTypedArray())
            Column(Modifier.fillMaxWidth().card(12.dp).padding(10.dp), Arrangement.spacedBy(4.dp)) {
                Row(horizontalArrangement = Arrangement.spacedBy(14.dp), verticalAlignment = Alignment.CenterVertically) {
                    for ((on, c, n) in listOf(Triple(run.hilly, Look.primary, "Elevation"), Triple(run.timed, Look.accent, "Speed"))) if (on) Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) { Box(Modifier.size(9.dp).clip(CircleShape).background(c)); Small(n, color = Look.ink, weight = FontWeight.SemiBold) }
                    Small("Slide to look around")
                }
                ReplayChart(run, at) { seek(it) }
            }
            WideButton(if (playing) "Pause" else if (at >= 1) "Replay again" else if (at > 0) "Keep going" else "Replay track", if (playing) Icons.Filled.Pause else if (at >= 1) Icons.Filled.Replay else Icons.Filled.PlayArrow) { playing = !playing }
        }
    }
}

// Elevation as a filled hill, speed as a dashed line, and a pin where the replay is. Slide a finger along it to look around.
@Composable
private fun ReplayChart(run: ReplayTrack, at: Double, seek: (Double) -> Unit) {
    val look = remember(run) { (0..120).map { run.spot(it / 120.0) } }
    Canvas(Modifier.fillMaxWidth().height(80.dp).semantics { contentDescription = "Place along the track: ${two(at * run.miles, 1)} of ${two(run.miles, 1)} miles" }.pointerInput(run) {
        awaitEachGesture { val down = awaitFirstDown(); down.consume(); seek(down.position.x / size.width.toDouble()); drag(down.id) { it.consume(); seek(it.position.x / size.width.toDouble()) } }
    }) {
        val base = size.height - 4.dp.toPx(); val top = 14.dp.toPx()
        fun line(low: Double, span: Double, value: (ReplayTrack.Spot) -> Double) = Path().apply {
            look.forEachIndexed { i, s -> val x = i / 120f * size.width; val y = base - ((value(s) - low) / span).toFloat() * (base - top); if (i == 0) moveTo(x, y) else lineTo(x, y) }
        }
        if (run.hilly) {
            val hill = line(run.low, max(120.0, run.high - run.low)) { it.feet }
            drawPath(Path().apply { addPath(hill); lineTo(size.width, size.height); lineTo(0f, size.height); close() }, Look.primary.copy(alpha = 0.18f))
            drawPath(hill, Look.primary, style = Stroke(2.5.dp.toPx(), join = StrokeJoin.Round))
        }
        if (run.timed) drawPath(line(0.0, max(20.0, look.maxOf { it.mph })) { it.mph }, Look.accent, style = Stroke(2.dp.toPx(), join = StrokeJoin.Round, pathEffect = if (run.hilly) PathEffect.dashPathEffect(floatArrayOf(6.dp.toPx(), 4.dp.toPx())) else null))
        val x = (at * size.width).toFloat()
        drawLine(Look.ink, Offset(x, 4.dp.toPx()), Offset(x, size.height), 2.dp.toPx())
        drawCircle(Look.ink, 6.dp.toPx(), Offset(x, 6.dp.toPx())); drawCircle(Look.gold, 4.dp.toPx(), Offset(x, 6.dp.toPx()))
    }
}
