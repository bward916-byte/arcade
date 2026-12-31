package com.brianward.quartzsitecampfire

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.sin

private fun rgb(r: Double, g: Double, b: Double) = Color(r.toFloat(), g.toFloat(), b.toFloat())

// The pictures are drawn on a sheet measured in dp, so they look the same on every screen.
private class Paper(val d: DrawScope) {
    val k = d.density.toDouble()
    val w = d.size.width / k
    val h = d.size.height / k
    fun p(x: Double, y: Double) = Offset((x * k).toFloat(), (y * k).toFloat())
    fun box(x: Double, y: Double, bw: Double, bh: Double, c: Color, round: Double = 0.0, a: Double = 1.0) =
        d.drawRoundRect(c, p(x, y), Size((bw * k).toFloat(), (bh * k).toFloat()), CornerRadius((round * k).toFloat()), alpha = a.toFloat())
    fun oval(x: Double, y: Double, bw: Double, bh: Double, c: Color, a: Double = 1.0) = d.drawOval(c, p(x, y), Size((bw * k).toFloat(), (bh * k).toFloat()), a.coerceIn(0.0, 1.0).toFloat())
    fun glow(x: Double, y: Double, r: Double, c: Color, a: Double) = d.drawCircle(Brush.radialGradient(listOf(c.copy(alpha = a.coerceIn(0.0, 1.0).toFloat()), c.copy(alpha = 0f)), p(x, y), (r * k).toFloat()), (r * k).toFloat(), p(x, y))
    fun sky(c: List<Color>) = d.drawRect(Brush.verticalGradient(c))
    fun shape(c: Color, vararg pts: Pair<Double, Double>, a: Double = 1.0) = d.drawPath(path { pts.forEachIndexed { i, q -> if (i == 0) to(q.first, q.second) else line(q.first, q.second) }; done() }, c, a.toFloat())
    fun fill(c: Color, make: Pen.() -> Unit) = d.drawPath(path(make), c)
    fun stroke(c: Color, wide: Double, dash: PathEffect? = null, make: Pen.() -> Unit) = d.drawPath(path(make), c, style = Stroke((wide * k).toFloat(), cap = StrokeCap.Round, join = StrokeJoin.Round, pathEffect = dash))
    private fun path(make: Pen.() -> Unit) = Path().also { Pen(it, k).make() }
    fun land(ridge: List<Pair<Double, Double>>, hill: Color, ground: Color, top: Double) {
        fill(hill) { to(0.0, h * 0.78); ridge.forEach { line(w * it.first, h * it.second) }; line(w, h); line(0.0, h); done() }
        box(0.0, h * top, w, h * (1 - top), ground)
    }
    fun saguaro(x: Double, y: Double, tall: Double, c: Color) = stroke(c, max(4.0, tall * 0.16)) {
        to(x, y); line(x, y - tall)
        to(x, y - tall * 0.45); line(x - tall * 0.22, y - tall * 0.45); line(x - tall * 0.22, y - tall * 0.72)
        to(x, y - tall * 0.60); line(x + tall * 0.22, y - tall * 0.60); line(x + tall * 0.22, y - tall * 0.85)
    }
    fun stars(at: List<Pair<Double, Double>>, t: Double, size: Double = 2.2) = at.forEachIndexed { i, s -> oval(w * s.first, h * s.second, size, size, Color.White, 0.35 + 0.45 * (0.5 + 0.5 * sin(t * 1.3 + i * 1.7))) }
}
private class Pen(val path: Path, val k: Double) {
    private fun f(v: Double) = (v * k).toFloat()
    fun to(x: Double, y: Double) = path.moveTo(f(x), f(y))
    fun line(x: Double, y: Double) = path.lineTo(f(x), f(y))
    fun quad(cx: Double, cy: Double, x: Double, y: Double) = path.quadraticTo(f(cx), f(cy), f(x), f(y))
    fun done() = path.close()
}

// The desert scene at the top of a tab: campfire, the big tent or a storm, each one moving.
@Composable
fun DesertBanner(title: String, subtitle: String = "", scene: String = "campfire", height: Dp = 150.dp) {
    val t by sceneTime()
    Box(Modifier.fillMaxWidth().height(height).clip(RoundedCornerShape(18.dp))) {
        Canvas(Modifier.fillMaxSize()) {
            val s = Paper(this)
            when (scene) { "bigtop" -> s.bigTop(t); "storm" -> s.storm(t); else -> s.campfire(t) }
        }
        Column(Modifier.padding(14.dp)) {
            val shade = TextStyle(shadow = Shadow(Color(0x88000000), Offset(0f, 2f), 6f))
            Text(title, color = Color.White, fontSize = 24.sp, fontWeight = FontWeight.ExtraBold, style = shade)
            if (subtitle.isNotEmpty()) Text(subtitle, color = Color.White, fontSize = 13.sp, fontWeight = FontWeight.SemiBold, style = shade)
        }
    }
}

private fun Paper.campfire(t: Double) {
    sky(listOf(rgb(0.16, 0.20, 0.42), rgb(0.52, 0.30, 0.52), rgb(0.93, 0.52, 0.33), rgb(0.98, 0.78, 0.48)))
    stars(listOf(0.08 to 0.12, 0.22 to 0.30, 0.36 to 0.10, 0.52 to 0.22, 0.66 to 0.08, 0.80 to 0.26, 0.93 to 0.12, 0.45 to 0.36), t)
    val sx = w * 0.74; val sy = h * 0.60
    glow(sx, sy, 46.0, rgb(1.0, 0.93, 0.70), 0.85)
    oval(sx - 16, sy - 16, 32.0, 32.0, rgb(1.0, 0.95, 0.78))
    fill(rgb(0.42, 0.26, 0.40)) {
        to(0.0, h * 0.74)
        for (q in listOf(0.10 to 0.60, 0.20 to 0.68, 0.32 to 0.52, 0.44 to 0.66, 0.58 to 0.58, 0.70 to 0.70, 0.84 to 0.56, 1.0 to 0.68)) line(w * q.first, h * q.second)
        line(w, h); line(0.0, h); done()
    }
    fill(rgb(0.20, 0.13, 0.20)) { to(0.0, h * 0.84); quad(w * 0.25, h * 0.74, w * 0.5, h * 0.80); quad(w * 0.78, h * 0.88, w, h * 0.82); line(w, h); line(0.0, h); done() }
    val dark = rgb(0.12, 0.08, 0.13)
    saguaro(w * 0.10, h * 0.86, 40.0, dark); saguaro(w * 0.30, h * 0.82, 26.0, dark); saguaro(w * 0.92, h * 0.86, 46.0, dark)
    val rx = w * 0.52; val ry = h * 0.66
    box(rx, ry, 62.0, 24.0, dark, 5.0)
    box(rx + 8, ry + 5, 14.0, 8.0, rgb(1.0, 0.85, 0.5), 2.0); box(rx + 28, ry + 5, 14.0, 8.0, rgb(1.0, 0.85, 0.5), 2.0, 0.7)
    for (dx in listOf(14.0, 48.0)) oval(rx + dx - 5, ry + 20, 10.0, 10.0, dark)
    // The campfire: a glow, two logs and three flames that move.
    val fx = w * 0.40; val fy = h * 0.90
    glow(fx, fy, 34.0, rgb(1.0, 0.6, 0.1), 0.55 + 0.2 * (0.5 + 0.5 * sin(t * 9) * sin(t * 5.3)))
    listOf(rgb(0.86, 0.24, 0.10), rgb(1.0, 0.58, 0.0), rgb(1.0, 0.85, 0.1)).forEachIndexed { i, tone ->
        val tall = (22 - i * 6) * (0.85 + 0.25 * sin(t * (7 + i * 2) + i)); val wide = 9 - i * 2.5; val sway = 2.5 * sin(t * 6 + i * 1.3)
        fill(tone) { to(fx - wide, fy); quad(fx - wide, fy - tall * 0.6, fx + sway, fy - tall); quad(fx + wide, fy - tall * 0.6, fx + wide, fy); done() }
    }
    stroke(rgb(0.30, 0.17, 0.10), 4.0) { to(fx - 13, fy + 3); line(fx + 13, fy - 2); to(fx - 13, fy - 2); line(fx + 13, fy + 3) }
}

// Shows: the big tent at night, with pennants on top, a string of lights that twinkle and gems that glint.
private fun Paper.bigTop(t: Double) {
    sky(listOf(rgb(0.07, 0.08, 0.24), rgb(0.20, 0.14, 0.40), rgb(0.45, 0.22, 0.46)))
    stars(listOf(0.06 to 0.16, 0.16 to 0.34, 0.30 to 0.12, 0.44 to 0.26, 0.60 to 0.10, 0.74 to 0.30, 0.90 to 0.14, 0.52 to 0.40, 0.95 to 0.36), t, 2.4)
    land(listOf(0.14 to 0.66, 0.30 to 0.72, 0.50 to 0.64, 0.70 to 0.72, 0.86 to 0.66, 1.0 to 0.70), rgb(0.18, 0.12, 0.28), rgb(0.11, 0.08, 0.16), 0.84)
    val left = w * 0.52; val right = w * 0.95; val eave = h * 0.62; val floor = h * 0.86
    val peaks = listOf(left + (right - left) * 0.30, left + (right - left) * 0.70)
    val white = rgb(0.98, 0.95, 0.88); val red = rgb(0.78, 0.22, 0.20)
    fill(white) { to(left, eave); line(peaks[0], h * 0.44); quad((left + right) / 2, h * 0.56, peaks[1], h * 0.44); line(right, eave); done() }
    for (i in 0 until 8) box(left + (right - left) * i / 8, eave, (right - left) / 8, floor - eave, if (i % 2 == 0) red else white)
    box((left + right) / 2 - 9, floor - 20, 18.0, 20.0, rgb(1.0, 0.84, 0.45), 8.0)
    peaks.forEachIndexed { i, x ->
        val y = h * 0.44
        box(x - 1, y - 16, 2.0, 16.0, white)
        shape(rgb(0.99, 0.74, 0.20), x + 1 to y - 16, x + 15 to y - 12 + 3 * sin(t * 4 + i * 2), x + 1 to y - 8)
    }
    val ax = w * 0.06; val ay = h * 0.46; val bx = left + 2; val by = eave - 2
    box(ax - 1.5, ay, 3.0, floor - ay, rgb(0.10, 0.08, 0.14))
    stroke(Color.White.copy(alpha = 0.35f), 1.0) { to(ax, ay); quad((ax + bx) / 2, h * 0.74, bx, by) }
    val bulbs = listOf(rgb(1.0, 0.84, 0.4), rgb(1.0, 0.5, 0.4), rgb(0.5, 0.9, 0.8), rgb(0.8, 0.6, 1.0))
    for (i in 0 until 9) {
        val q = (i + 0.5) / 9
        oval(ax + (bx - ax) * q - 3.5, ay + (by - ay) * q + sin(q * PI) * h * 0.13, 7.0, 7.0, bulbs[i % 4], 0.55 + 0.45 * (0.5 + 0.5 * sin(t * 3 + i * 1.4)))
    }
    listOf(0.18 to rgb(0.45, 0.85, 0.95), 0.27 to rgb(0.75, 0.55, 0.98), 0.36 to rgb(0.98, 0.62, 0.72)).forEachIndexed { i, g ->
        val x = w * g.first; val y = h * 0.80
        shape(g.second, x - 9 to y - 5, x - 5 to y - 11, x + 5 to y - 11, x + 9 to y - 5, x to y + 7)
        oval(x - 5, y - 10, 4.0, 4.0, Color.White, max(0.0, sin(t * 2 + i * 2.1)))
    }
}

// Alerts: weather coming in. Clouds drift, rain slants down, lightning flickers and a flag snaps in the wind.
private fun Paper.storm(t: Double) {
    sky(listOf(rgb(0.16, 0.18, 0.26), rgb(0.32, 0.33, 0.42), rgb(0.74, 0.58, 0.44)))
    if (t % 5 < 0.18 && t > 1) {
        box(0.0, 0.0, w, h, Color.White, a = 0.25)
        stroke(rgb(1.0, 0.96, 0.75), 2.5) { to(w * 0.70, h * 0.26); line(w * 0.66, h * 0.44); line(w * 0.71, h * 0.44); line(w * 0.65, h * 0.66) }
    }
    land(listOf(0.10 to 0.66, 0.24 to 0.58, 0.40 to 0.70, 0.56 to 0.60, 0.74 to 0.70, 0.90 to 0.62, 1.0 to 0.68), rgb(0.30, 0.26, 0.32), rgb(0.42, 0.34, 0.28), 0.84)
    stroke(Color.White.copy(alpha = 0.35f), 1.0) {
        for (i in 0 until 26) { val x = (i * 0.041 + t * 0.35) % 1.1 * w; val y = (i * 0.37 + t * 1.6) % 1.0 * h * 0.84; to(x, y); line(x - 4, y + 10) }
    }
    val cloud = rgb(0.22, 0.23, 0.30)
    for (i in 0 until 3) {
        val x = ((i * 0.42 + t * (0.012 + i * 0.006)) % 1.4 - 0.2) * w; val y = h * (0.20 + i * 0.07)
        oval(x, y, 70.0, 26.0, cloud); oval(x + 22, y - 14, 54.0, 34.0, cloud); oval(x + 52, y - 2, 62.0, 26.0, cloud)
    }
    val px = w * 0.16
    box(px - 1.5, h * 0.46, 3.0, h * 0.42, rgb(0.12, 0.10, 0.12))
    shape(rgb(0.92, 0.42, 0.12), px + 1 to h * 0.47, px + 30 to h * 0.50 + 4 * sin(t * 9), px + 1 to h * 0.60)
    saguaro(w * 0.88, h * 0.88, 44.0, rgb(0.12, 0.14, 0.14))
}

// A rig rolling in at night, its headlights on the road, with a neighbour's campfire and tonight's real moon.
@Composable
fun LateArt() {
    val t by sceneTime(33)
    val moon = DesertSky.moon()
    Canvas(Modifier.fillMaxWidth().height(150.dp).clip(RoundedCornerShape(18.dp))) { Paper(this).arriving(if (t == 0.0) 0.0 else t, moon) }
}

private fun Paper.arriving(t: Double, moon: Pair<Int, Boolean>) {
    sky(listOf(rgb(0.06, 0.10, 0.23), rgb(0.20, 0.22, 0.42), rgb(0.42, 0.29, 0.45)))
    for (i in 0 until 34) { val r = if (i % 5 == 0) 3.0 else 1.8; oval((i * 173 % 900) / 900.0 * w, 6 + (i * 61 % 92) / 190.0 * h, r, r, Color.White, 0.35 + 0.6 * (0.5 + 0.5 * sin(t * 1.2 + i * 1.9))) }
    val cx = w * 0.72; val cy = h * 0.23; val r = 14.0
    oval(cx - r, cy - r, r * 2, r * 2, rgb(0.23, 0.26, 0.44))
    val side = if (moon.second) 1.0 else -1.0; val bulge = moon.first / 50.0 - 1
    fill(rgb(0.97, 0.94, 0.81)) {
        for (i in 0..24) { val a = i / 24.0 * PI; val x = cx + side * r * sin(a); val y = cy - r * cos(a); if (i == 0) to(x, y) else line(x, y) }
        for (i in 24 downTo 0) { val a = i / 24.0 * PI; line(cx - side * r * bulge * sin(a), cy - r * cos(a)) }
        done()
    }
    fun ground(c: Color, pts: List<Pair<Double, Double>>) = fill(c) { to(0.0, h); pts.forEach { line(w * it.first, h * it.second) }; line(w, h); done() }
    ground(rgb(0.14, 0.16, 0.30), listOf(0.0 to 0.67, 0.10 to 0.49, 0.18 to 0.59, 0.30 to 0.36, 0.42 to 0.60, 0.55 to 0.46, 0.68 to 0.64, 0.80 to 0.43, 0.92 to 0.61, 1.0 to 0.49))
    ground(rgb(0.29, 0.23, 0.27), listOf(0.0 to 0.78, 0.25 to 0.73, 0.5 to 0.75, 0.75 to 0.73, 1.0 to 0.70))
    val road = h * 0.93
    box(0.0, road - 3, w, 9.0, rgb(0.17, 0.15, 0.20))
    saguaro(w * 0.09, h * 0.80, 45.0, rgb(0.05, 0.08, 0.15)); saguaro(w * 0.95, h * 0.78, 40.0, rgb(0.05, 0.08, 0.15))
    val nx = w * 0.74; val ny = h * 0.79; val lamp = rgb(1.0, 0.84, 0.48)
    box(nx, ny - 22, 40.0, 18.0, rgb(0.85, 0.83, 0.77), 4.0)
    box(nx + 6, ny - 18, 10.0, 7.0, lamp); box(nx + 21, ny - 18, 10.0, 7.0, lamp)
    for (x in listOf(9.0, 31.0)) oval(nx + x - 4, ny - 8, 8.0, 8.0, Color(0xDD000000))
    val fx = nx + 56; val fy = ny - 2; val flick = 1 + 0.14 * sin(t * 11) + 0.06 * sin(t * 23)
    glow(fx, fy - 8, 24.0, rgb(1.0, 0.6, 0.1), 0.55)
    fill(rgb(1.0, 0.62, 0.24)) { to(fx - 6, fy); quad(fx - 8, fy - 9, fx, fy - 18 * flick); quad(fx + 8, fy - 9, fx + 6, fy); done() }
    // The rig rolls in over six seconds, slowing as it arrives.
    val x = -130 + (w * 0.22 + 130) * (1 - (1 - min(1.0, t / 6)).pow(3)); val y = road
    d.drawPath(Path().apply { val a = p(x + 84, y - 11); moveTo(a.x, a.y); for (q in listOf(p(x + 200, y - 24), p(x + 200, y + 2))) lineTo(q.x, q.y); close() },
        Brush.horizontalGradient(listOf(rgb(1.0, 0.91, 0.66).copy(alpha = 0.7f), Color(0x00FFE8A8)), p(x + 84, y).x, p(x + 200, y).x))
    shape(rgb(0.96, 0.93, 0.87), x to y - 4, x to y - 36, x + 62 to y - 36, x + 84 to y - 16, x + 86 to y - 4)
    box(x, y - 14, 84.0, 5.0, rgb(0.76, 0.26, 0.10))
    for (wx in listOf(8.0, 30.0)) box(x + wx, y - 30, 15.0, 10.0, lamp)
    shape(rgb(0.62, 0.78, 0.85), x + 57 to y - 31, x + 63 to y - 31, x + 75 to y - 19, x + 57 to y - 19)
    for (wx in listOf(18.0, 66.0)) { oval(x + wx - 7, y - 10, 14.0, 14.0, rgb(0.09, 0.07, 0.11)); oval(x + wx - 2.5, y - 5.5, 5.0, 5.0, Color.Gray) }
}

// The picture on every "Am I on BLM land?" button: sun, yellow BLM hills, a saguaro and a camper, with rings spreading from it.
@Composable
fun LandArt() {
    val t by sceneTime()
    Canvas(Modifier.size(96.dp, 60.dp).clip(RoundedCornerShape(10.dp))) {
        with(Paper(this)) {
            box(0.0, 0.0, w, h, rgb(0.043, 0.31, 0.294))
            oval(68.0, 8.0, 16.0, 16.0, rgb(1.0, 0.82, 0.4))
            fun hills(lift: Double, c: Color) = fill(c) { val top = h * 0.62 + lift; to(0.0, top + 6); quad(w * 0.22, top - 16 + lift, w * 0.45, top + 4); quad(w * 0.72, top + 14 - lift, w, top); line(w, h); line(0.0, h); done() }
            hills(0.0, rgb(0.914, 0.769, 0.416)); hills(8.0, rgb(0.831, 0.647, 0.235))
            saguaro(20.0, 48.0, 25.0, rgb(0.122, 0.478, 0.302))
            box(46.0, 36.0, 24.0, 12.0, Color.White, 3.0)
            box(49.5, 38.5, 7.0, 5.0, rgb(0.49, 0.827, 0.988), 1.0); box(60.0, 38.5, 6.0, 5.0, rgb(0.49, 0.827, 0.988), 1.0)
            oval(49.0, 46.0, 6.0, 6.0, Color.Black); oval(62.0, 46.0, 6.0, 6.0, Color.Black)
            for (n in 0 until 3) { val q = ((t / 2.4 + n / 3.0) % 1.0); d.drawCircle(Color.White, ((5 + 18 * q) * k).toFloat(), p(58.0, 38.0), (0.95 * (1 - q)).toFloat(), Stroke((2.5 * k).toFloat())) }
            oval(53.5, 33.5, 9.0, 9.0, rgb(0.10, 0.45, 0.91)); d.drawCircle(Color.White, (4.5 * k).toFloat(), p(58.0, 38.0), style = Stroke((2 * k).toFloat()))
        }
    }
}
