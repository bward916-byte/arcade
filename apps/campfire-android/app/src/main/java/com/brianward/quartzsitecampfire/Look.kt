package com.brianward.quartzsitecampfire

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.browser.customtabs.CustomTabsIntent
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.LinkAnnotation
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextLinkStyles
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.withLink
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay

// The town: Quartzsite, as on the iPhone.
object Town {
    const val LAT = 33.655
    const val LON = -114.215
    const val SOUTH = 33.2; const val NORTH = 34.25; const val WEST = -114.75; const val EAST = -113.85     // outside this, "Am I on BLM land?" asks the national record
}

// The site's colors.
object Look {
    val primary = Color(0xFF0A6F69)
    val accent = Color(0xFFC2431A)
    val soft = Color(0xFFDEEEEA)
    val page = Color(0xFFECE8E1)
    val card = Color(0xFFFEFCF7)
    val ink = Color(0xFF1B1A22)
    val quiet = Color(0xFF5F5C57)
    val line = Color(0x22000000)
    val night = Color(0xFF2C2350)
    val gold = Color(0xFFFFB35C)
    val late = Color(0xFF2F3566)
    fun hex(raw: String): Color = Color(0xFF000000 or (raw.removePrefix("#").toLongOrNull(16) ?: 0x0a6f69))
}

fun Modifier.card(radius: Dp = 16.dp, edge: Color = Look.line, width: Dp = 1.dp) =
    clip(RoundedCornerShape(radius)).background(Look.card).border(BorderStroke(width, edge), RoundedCornerShape(radius))

@Composable fun Heading(text: String, modifier: Modifier = Modifier) = Text(text, modifier.semantics { heading() }, fontSize = 20.sp, fontWeight = FontWeight.Bold)
@Composable fun Body(text: String, modifier: Modifier = Modifier, color: Color = Color.Unspecified, weight: FontWeight? = null) = Text(text, modifier, fontSize = 15.sp, lineHeight = 21.sp, color = color, fontWeight = weight)
@Composable fun Small(text: String, modifier: Modifier = Modifier, color: Color = Look.quiet, weight: FontWeight? = null) = Text(text, modifier, fontSize = 13.sp, lineHeight = 18.sp, color = color, fontWeight = weight)

// The one look for every button in a form or a list: a filled bar, never bare coloured text.
// strong is the main action on the screen; the softer kind is for everything else.
@Composable
fun WideButton(text: String, icon: ImageVector? = null, modifier: Modifier = Modifier.fillMaxWidth(), strong: Boolean = true, tint: Color = Look.primary, enabled: Boolean = true, onClick: () -> Unit) {
    val ink = if (strong) Color.White else tint
    Row(modifier.heightIn(min = 46.dp).alpha(if (enabled) 1f else 0.45f).clip(RoundedCornerShape(12.dp)).background(if (strong) tint else tint.copy(alpha = 0.13f))
        .clickable(enabled = enabled, role = Role.Button, onClick = onClick).padding(horizontal = 12.dp, vertical = 10.dp),
        Arrangement.spacedBy(8.dp, Alignment.CenterHorizontally), Alignment.CenterVertically) {
        if (icon != null) Icon(icon, null, Modifier.size(19.dp), tint = ink)
        Text(text, color = ink, fontSize = 15.sp, fontWeight = FontWeight.SemiBold, textAlign = TextAlign.Center)
    }
}

// A choice in a row of choices; the row wraps onto more lines.
@Composable
fun Chip(name: String, on: Boolean, onClick: () -> Unit) {
    Box(Modifier.heightIn(min = 42.dp).clip(CircleShape).background(if (on) Look.primary else Look.card).border(1.dp, if (on) Color.Transparent else Color(0x66000000), CircleShape)
        .clickable(role = Role.RadioButton, onClick = onClick).semantics { selected = on }.padding(horizontal = 15.dp, vertical = 9.dp), Alignment.Center) {
        Text(name, color = if (on) Color.White else Look.ink, fontSize = 15.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
    }
}

// Two or three choices side by side in one bar.
@Composable
fun Segments(options: List<Pair<String, String>>, value: String, modifier: Modifier = Modifier, pick: (String) -> Unit) {
    Row(modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(Color(0x17000000)).padding(3.dp)) {
        for ((id, name) in options) {
            val on = id == value
            Box(Modifier.weight(1f).heightIn(min = 40.dp).clip(RoundedCornerShape(10.dp)).background(if (on) Look.primary else Color.Transparent)
                .clickable(role = Role.Tab) { pick(id) }.semantics { selected = on }, Alignment.Center) {
                Text(name, color = if (on) Color.White else Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp, maxLines = 1)
            }
        }
    }
}

// A box to type in never carries its own name or instructions inside it: its name sits above it.
@Composable
fun TypeBox(label: String, value: String, change: (String) -> Unit, modifier: Modifier = Modifier, lines: Int = 1, wrong: Boolean = false, action: ImeAction = ImeAction.Default, keys: KeyboardType = KeyboardType.Text, done: () -> Unit = {}) {
    Column(modifier) {
        Small(label, weight = FontWeight.SemiBold)
        Spacer(Modifier.height(4.dp))
        Row(Modifier.fillMaxWidth().heightIn(min = if (lines > 1) 120.dp else 46.dp).clip(RoundedCornerShape(12.dp)).background(Look.card)
            .border(if (wrong) 2.dp else 1.dp, if (wrong) Look.accent else Color(0x73000000), RoundedCornerShape(12.dp)).padding(start = 12.dp),
            verticalAlignment = if (lines > 1) Alignment.Top else Alignment.CenterVertically) {
            BasicTextField(value, change, Modifier.weight(1f).padding(vertical = 12.dp).semantics { contentDescription = label }, singleLine = lines == 1, minLines = lines,
                textStyle = TextStyle(fontSize = 16.sp, color = Look.ink), cursorBrush = SolidColor(Look.primary),
                keyboardOptions = KeyboardOptions(capitalization = if (keys == KeyboardType.Text) KeyboardCapitalization.Sentences else KeyboardCapitalization.None, keyboardType = keys, imeAction = action), keyboardActions = KeyboardActions(onAny = { done() }))
            if (lines == 1 && value.isNotEmpty()) {
                Box(Modifier.size(44.dp).clip(CircleShape).clickable(role = Role.Button) { change("") }, Alignment.Center) {
                    Icon(Icons.Filled.Close, "Clear", Modifier.size(20.dp), tint = Look.quiet)
                }
            } else Spacer(Modifier.width(12.dp))
        }
    }
}

@Composable
fun RoundButton(icon: ImageVector, label: String, modifier: Modifier = Modifier, size: Dp = 46.dp, back: Color = Look.soft, onClick: () -> Unit) {
    Box(modifier.size(size).clip(CircleShape).background(back).clickable(role = Role.Button, onClick = onClick), Alignment.Center) {
        Icon(icon, label, Modifier.size(size * 0.5f), tint = Look.primary)
    }
}

// A screen that opens over the tabs, with its name and a way to close it.
@Composable
fun OverScreen(title: String, close: () -> Unit, scroll: Boolean = true, content: @Composable ColumnScope.() -> Unit) {
    Column(Modifier.fillMaxSize().background(Look.page).clickable(enabled = false) {}.safeDrawingPadding()) {
        Row(Modifier.fillMaxWidth().padding(start = 16.dp, end = 10.dp, top = 6.dp, bottom = 6.dp), verticalAlignment = Alignment.CenterVertically) {
            Text(title, Modifier.weight(1f).semantics { heading() }, fontSize = 20.sp, fontWeight = FontWeight.Bold, maxLines = 2, overflow = TextOverflow.Ellipsis)
            RoundButton(Icons.Filled.Close, "Close", onClick = close)
        }
        if (scroll) Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp).padding(bottom = 24.dp), Arrangement.spacedBy(12.dp), content = content)
        else content()
    }
}

// The guide's own icons, the same drawings as the website. A plain building stands in for one this version does not have yet.
object GuideIcons {
    private val all = mapOf("ask" to R.drawable.ic_ask, "back" to R.drawable.ic_back, "bed" to R.drawable.ic_bed, "book" to R.drawable.ic_book, "bus" to R.drawable.ic_bus, "cactus" to R.drawable.ic_cactus,
        "cal" to R.drawable.ic_cal, "cart" to R.drawable.ic_cart, "doc" to R.drawable.ic_doc, "drop" to R.drawable.ic_drop, "dusk" to R.drawable.ic_dusk, "eat" to R.drawable.ic_eat, "find" to R.drawable.ic_find,
        "flag" to R.drawable.ic_flag, "fuel" to R.drawable.ic_fuel, "gauge" to R.drawable.ic_gauge, "gem" to R.drawable.ic_gem, "hammer" to R.drawable.ic_hammer, "heart" to R.drawable.ic_heart, "leafc" to R.drawable.ic_leafc,
        "mail" to R.drawable.ic_mail, "map" to R.drawable.ic_map, "moon" to R.drawable.ic_moon, "music" to R.drawable.ic_music, "paw" to R.drawable.ic_paw, "people" to R.drawable.ic_people, "phone" to R.drawable.ic_phone,
        "photo" to R.drawable.ic_photo, "pick" to R.drawable.ic_pick, "plus" to R.drawable.ic_plus, "rv" to R.drawable.ic_rv, "skoolie" to R.drawable.ic_skoolie, "sun" to R.drawable.ic_sun, "sxs" to R.drawable.ic_sxs,
        "tank" to R.drawable.ic_tank, "temp" to R.drawable.ic_temp, "tent" to R.drawable.ic_tent, "tire" to R.drawable.ic_tire, "tool" to R.drawable.ic_tool, "town" to R.drawable.ic_town, "wagon" to R.drawable.ic_wagon,
        "wash" to R.drawable.ic_wash, "wave" to R.drawable.ic_wave, "web" to R.drawable.ic_web, "wifi" to R.drawable.ic_wifi)
    fun of(name: String) = all[name] ?: R.drawable.ic_town
}

@Composable
fun GuideIcon(name: String, tint: Color, size: Dp = 40.dp) {
    Box(Modifier.size(size).clip(RoundedCornerShape(size * 0.27f)).background(tint), Alignment.Center) {
        Icon(painterResource(GuideIcons.of(name)), null, Modifier.size(size * 0.58f), tint = Color.White)
    }
}

// The guide's text with every "BLM" and "LTVA" turned into a way to open the free-versus-permit comparison.
private val campWords = Regex("\\b(BLM|LTVAs?|Long[- ]Term Visitor Areas?)\\b")
fun linked(text: String): AnnotatedString = buildAnnotatedString {
    var from = 0
    for (m in campWords.findAll(text)) {
        append(text.substring(from, m.range.first))
        withLink(LinkAnnotation.Clickable("compare", TextLinkStyles(SpanStyle(color = Look.primary, textDecoration = TextDecoration.Underline))) { App.sheet = Sheet.Compare }) { append(m.value) }
        from = m.range.last + 1
    }
    append(text.substring(from))
}

// ---- leaving the app: a web page, a phone number, a map ----

fun Context.openWeb(address: String) {
    runCatching { CustomTabsIntent.Builder().setShowTitle(true).build().launchUrl(this, Uri.parse(address)) }.onFailure { openAny(address) }
}
fun Context.openAny(address: String) { runCatching { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(address)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } }
fun Context.dial(number: String) { runCatching { startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:" + number.filter { it.isDigit() })).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } }
fun Context.directions(to: String) = openAny("https://www.google.com/maps/dir/?api=1&destination=" + Uri.encode(to))
fun Context.share(words: String) {
    runCatching { startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, words), null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
}

// Seconds since a moving picture came on the screen. It stands still when the phone is set to have no animations.
@Composable
fun sceneTime(step: Long = 80): State<Double> {
    val context = LocalContext.current
    val still = remember { Settings.Global.getFloat(context.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) == 0f }
    return produceState(0.0) {
        if (still) return@produceState
        val began = System.nanoTime()
        while (true) { delay(step); value = (System.nanoTime() - began) / 1e9 }
    }
}
