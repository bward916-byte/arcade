package com.brianward.quartzsitecampfire

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.location.Location
import android.net.Uri
import android.os.Build
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.waitForUpOrCancellation
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.FormatListBulleted
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import coil.compose.AsyncImage
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.UUID
import kotlin.math.max
import kotlin.math.min

// What the tracker is showing, kept while another tab is open.
object Tracking {
    var base by mutableStateOf("street")          // street, sat or topo
    var extras by mutableStateOf(emptySet<String>())
    var all by mutableStateOf(false)              // every saved track at once
    var wide by mutableStateOf(false)             // full screen while recording
    var locked by mutableStateOf(false)           // touches are ignored until a long press
    var note by mutableStateOf("")
    var link by mutableStateOf("")                // the web link of the track on show, once made
    val hideBars get() = Recorder.recording && (wide || locked)

    fun open(track: SavedTrack?) { all = false; link = ""; note = ""; Shelf.shown = track }

    // Brings a GPX file in: a backup coming home, or a track from another app.
    suspend fun take(context: Context, uri: Uri) {
        if (Recorder.recording) { note = "Stop the track you are recording first, then open the file again."; return }
        Shelf.load()
        val found = withContext(Dispatchers.IO) { runCatching { context.contentResolver.openInputStream(uri)?.use { Gpx.read(it) } }.getOrNull().orEmpty() }
        if (found.isEmpty()) { note = "That file could not be read as a GPX track."; return }
        var last: SavedTrack? = null
        for (t in found) last = Shelf.tracks.firstOrNull { kotlin.math.abs(it.date - t.date) < 1 && it.pts.size == t.pts.size } ?: t.also { Shelf.save(it) }
        if (found.size == 1) open(last) else App.sheet = Sheet.Tracks
        Account.sync()
    }
}

private val trackLand = setOf("blm", "free", "ltva", "trust")

@Composable
fun TrackerScreen() {
    val context = LocalContext.current
    val screen = LocalView.current
    var me by remember { mutableStateOf<Location?>(null) }
    var askedPlace by remember { mutableStateOf(false) }
    val locate = rememberLocator { at -> me = at; if (at == null) Tracking.note = noLocation }

    LaunchedEffect(App.demo) {
        Shelf.load(); Account.sync(); MapKit.loadLand(); MapKit.loadRoutes()
        if (App.demo.startsWith("track") || App.demo == "replay") demoTrack()
        else if (!Recorder.recording && Shelf.shown == null && context.mayLocate() && !askedPlace) { askedPlace = true; locate() }
    }
    LaunchedEffect(Tracking.extras) { if (Tracking.extras.isNotEmpty()) MapKit.loadMines() }
    LaunchedEffect(Recorder.recording) { if (!Recorder.recording) { Tracking.wide = false; Tracking.locked = false } }
    DisposableEffect(Tracking.locked) { screen.keepScreenOn = Tracking.locked; onDispose { screen.keepScreenOn = false } }
    BackHandler(Tracking.hideBars) { if (!Tracking.locked) Tracking.wide = false }

    val start = rememberStarter()
    val shown = Shelf.shown
    val look = if (Recorder.recording) remember { TrackLook("live", EMPTY, EMPTY, null, true) } else if (Tracking.all) remember(Shelf.tracks.size) { lookOf(Shelf.tracks) } else remember(shown) { shown?.let { lookOf(it) } }

    Box(Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize()) {
            if (Recorder.recording && Tracking.wide) WideLine() else Column(Modifier.fillMaxWidth().padding(16.dp, 6.dp, 16.dp, 10.dp), Arrangement.spacedBy(10.dp)) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    WideButton(if (Shelf.tracks.isEmpty()) "My tracks" else "My tracks (${Shelf.tracks.size})", Icons.AutoMirrored.Filled.FormatListBulleted, Modifier.weight(1f), strong = false) { App.sheet = Sheet.Tracks }
                    RoundButton(Icons.Filled.AccountCircle, if (Account.signedIn) "Your account" else "Sign in to save your tracks") { App.sheet = Sheet.Account }
                    RoundButton(Icons.Filled.MyLocation, "Center the map on me") { locate() }
                    RoundButton(Icons.Filled.Layers, "Map type and offline map") { App.sheet = Sheet.TrackMap }
                }
                if (Recorder.recording) RecordingPanel() else if (Tracking.all) AllPanel { start(null) } else if (shown != null) TrackPanel(shown, start) else IdlePanel { start(null) }
                if (Tracking.note.isNotEmpty()) Small(Tracking.note, color = alarm, weight = FontWeight.SemiBold)
                if (OfflineMap.running) Small("Saving the offline map: ${OfflineMap.done} of ${OfflineMap.total} pieces. Stay on Wi-Fi and keep the app open.")
            }
            Box(Modifier.weight(1f).fillMaxWidth()) {
                CampMap(MapShows("track", Tracking.base, trackLand, setOf("blm", "off", "hike"), Tracking.extras, false, false), emptyList(), me, onMine = { App.sheet = Sheet.OldMine(it) }, track = look,
                    onSpot = { id -> (if (Recorder.recording) Recorder.marks.toList() else shown?.marks.orEmpty()).firstOrNull { it.id == id }?.let { App.sheet = Sheet.Spot(it) } }, follow = Recorder.recording && !Recorder.paused)
                if (!Recorder.recording && Shelf.tracks.isNotEmpty()) Box(Modifier.align(Alignment.BottomCenter).padding(bottom = 30.dp)) { Strip() }
            }
        }
        if (Tracking.locked && Recorder.recording) LockCover()
    }
}

// Starts a recording: asks for what is needed first, then begins, or carries on the track handed in.
@Composable
private fun rememberStarter(): (SavedTrack?) -> Unit {
    val context = LocalContext.current
    var waiting by remember { mutableStateOf<SavedTrack?>(null) }
    fun fine() = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
    fun go(from: SavedTrack?) {
        if (!fine()) { Tracking.note = "The tracker needs your precise location. Allow it for Campfire in Settings, then tap Start."; return }
        Tracking.open(null)
        Recorder.start(context, from)
    }
    val ask = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { go(waiting) }
    return { from ->
        waiting = from
        val want = ArrayList<String>()
        if (!fine()) { want.add(Manifest.permission.ACCESS_FINE_LOCATION); want.add(Manifest.permission.ACCESS_COARSE_LOCATION) }
        if (Build.VERSION.SDK_INT >= 33 && ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) want.add(Manifest.permission.POST_NOTIFICATIONS)
        if (want.isEmpty()) go(from) else ask.launch(want.toTypedArray())
    }
}

private fun stopAndSave(context: Context) {
    val track = Recorder.stop(context)
    if (track == null) { Tracking.note = "Nothing was saved: the phone never got a position, or it did not move."; return }
    Shelf.save(track)
    Tracking.open(track)
    Account.sync()
    // The first time a track is saved without an account, offer one: this is the moment it matters.
    if (!Account.signedIn && !Memory.on("askedSignIn")) { Memory.turn("askedSignIn", true); App.sheet = Sheet.Account }
}

// ---- the panels above the map ----

@Composable
fun Tiles(vararg items: Pair<String, String>) = Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
    for ((value, name) in items) Column(Modifier.weight(1f).card(12.dp).padding(4.dp, 7.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Text(value, fontSize = 20.sp, fontWeight = FontWeight.Bold, maxLines = 1)
        Text(name, fontSize = 11.sp, color = Look.quiet, maxLines = 1)
    }
}

// A small filled button with its picture above its name.
@Composable
private fun RowScope.Act(name: String, icon: ImageVector, tint: Color = Look.primary, onClick: () -> Unit) {
    Column(Modifier.weight(1f).clip(RoundedCornerShape(11.dp)).background(tint.copy(alpha = 0.13f)).clickable(role = Role.Button, onClick = onClick).padding(4.dp, 7.dp), Arrangement.spacedBy(2.dp), Alignment.CenterHorizontally) {
        Icon(icon, null, Modifier.size(20.dp), tint = tint)
        Text(name, color = tint, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
    }
}

@Composable
private fun clock(): String { val now by produceState(0L) { while (true) { value = System.currentTimeMillis(); delay(500) } }; return if (now >= 0) trackClock(Recorder.seconds()) else "" }

@Composable
private fun IdlePanel(start: () -> Unit) {
    if (!Account.signedIn) Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(Color(0xFFB85C00)).clickable(role = Role.Button) { App.sheet = Sheet.Account }.padding(12.dp, 9.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
        Icon(Icons.Filled.AccountCircle, null, tint = Color.White)
        Column(Modifier.weight(1f)) {
            Text(if (Account.dropped) "You were signed out" else "Sign in to save your tracks", color = Color.White, fontSize = 15.sp, fontWeight = FontWeight.Bold)
            Text(if (Account.dropped) "Sign in again to keep saving your tracks." else if (Shelf.tracks.isEmpty()) "Free. Keeps them safe and shows them on the website." else "Right now they are on this phone only. Free, takes a minute.", color = Color.White, fontSize = 12.sp, lineHeight = 15.sp)
        }
    }
    Column { Heading("Ready to track"); Small("Your track is drawn over BLM land and the known routes as you go. It keeps recording with the screen off.") }
    WideButton("Start tracking", Icons.Filled.FiberManualRecord, onClick = start)
}

@Composable
private fun RecordingPanel() {
    val context = LocalContext.current
    Tiles(two(Recorder.miles) to "miles", clock() to "time", two(Recorder.mph, 0) to "mph", two(Recorder.feet, 0) to "feet up")
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Act(if (Recorder.paused) "Resume" else "Pause", if (Recorder.paused) Icons.Filled.PlayArrow else Icons.Filled.Pause) { if (Recorder.paused) Recorder.resume() else Recorder.pause() }
        Act("Mark spot", Icons.Filled.AddLocationAlt) { App.sheet = Sheet.Mark(false) }
        Act("Photo", Icons.Filled.PhotoCamera) { App.sheet = Sheet.Mark(true) }
        Act("Full screen", Icons.Filled.Fullscreen) { Tracking.wide = true }
        Act("Lock", Icons.Filled.Lock) { Tracking.locked = true }
    }
    WideButton("Stop and save", Icons.Filled.Stop, tint = alarm) { stopAndSave(context) }
    if (Recorder.paused) Small("Paused. The clock and the miles wait until you tap Resume.")
    else if (Recorder.waiting) Small("Looking for the satellites. This can take a minute under an open sky.")
    else if (Recorder.marks.isNotEmpty()) Small(if (Recorder.marks.size == 1) "1 marked spot" else "${Recorder.marks.size} marked spots")
}

// Full screen while recording: one slim line of numbers over the map, and the way back.
@Composable
private fun WideLine() = Row(Modifier.fillMaxWidth().background(Look.card).padding(14.dp, 5.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
    Box(Modifier.size(10.dp).clip(CircleShape).background(if (Recorder.paused) Color(0xFFE08A1E) else alarm))
    Text(two(Recorder.miles) + " mi", fontWeight = FontWeight.Bold)
    Text(clock(), fontWeight = FontWeight.Bold)
    Text(two(Recorder.mph, 0) + " mph", Modifier.weight(1f), fontWeight = FontWeight.Bold, maxLines = 1)
    RoundButton(Icons.Filled.Lock, "Lock the screen", size = 42.dp) { Tracking.locked = true }
    RoundButton(Icons.Filled.FullscreenExit, "Leave full screen", size = 42.dp) { Tracking.wide = false }
}

// Locked: nothing on the screen answers a touch except a long press on the bar at the bottom.
@Composable
private fun LockCover() {
    var holding by remember { mutableStateOf(false) }
    Box(Modifier.fillMaxSize().pointerInput(Unit) { awaitPointerEventScope { while (true) awaitPointerEvent().changes.forEach { it.consume() } } }) {
        Column(Modifier.align(Alignment.BottomCenter).navigationBarsPadding().padding(16.dp).fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(if (holding) Color(0xE6000000) else Color(0xB8000000))
            .pointerInput(Unit) {
                awaitEachGesture {
                    awaitFirstDown(requireUnconsumed = false)
                    holding = true
                    val early = withTimeoutOrNull(2000) { waitForUpOrCancellation(); true }
                    holding = false
                    if (early == null) Tracking.locked = false
                }
            }.padding(16.dp, 14.dp), Arrangement.spacedBy(4.dp), Alignment.CenterHorizontally) {
            Text(if (holding) "Keep holding…" else "Screen locked", color = Color.White, fontSize = 17.sp, fontWeight = FontWeight.Bold)
            Text("Press and hold here for two seconds to unlock. Recording carries on.", color = Color.White, fontSize = 13.sp, textAlign = TextAlign.Center)
        }
    }
}

@Composable
private fun AllPanel(start: () -> Unit) {
    Heading("All your tracks")
    Tiles("${Shelf.tracks.size}" to "tracks", two(Shelf.tracks.sumOf { it.miles }, 1) to "miles in all", trackClock(Shelf.tracks.sumOf { it.seconds }.toLong()) to "time in all")
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        WideButton("New track", Icons.Filled.FiberManualRecord, Modifier.weight(1f), onClick = start)
        WideButton("Done", Icons.Filled.Check, Modifier.weight(1f), strong = false) { Tracking.all = false }
    }
}

@Composable
private fun TrackPanel(track: SavedTrack, start: (SavedTrack?) -> Unit) {
    val context = LocalContext.current
    var deleting by remember { mutableStateOf(false) }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(track.name, Modifier.weight(1f), fontSize = 19.sp, fontWeight = FontWeight.Bold, maxLines = 1, overflow = TextOverflow.Ellipsis)
        RoundButton(Icons.Filled.Edit, "Rename this track", size = 40.dp) { App.sheet = Sheet.Rename }
    }
    Tiles(two(track.miles) to "miles", track.clock to "time", (if (track.seconds > 0) two(track.miles / (track.seconds / 3600), 1) else "0") to "avg mph")
    WideButton("Replay track", Icons.Filled.PlayArrow, tint = Look.accent) { App.sheet = Sheet.Replay(track) }
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        WideButton("New track", Icons.Filled.FiberManualRecord, Modifier.weight(1f)) { start(null) }
        WideButton("Continue", Icons.Filled.Redo, Modifier.weight(1f), strong = false) { start(track) }
    }
    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Act("Share file", Icons.Filled.Share) { sendGpx(context, listOf(track), track.title ?: ("Campfire track " + track.started("yyyy-MM-dd HHmm"))) }
        Act("Info and link", Icons.Filled.Info) { App.sheet = Sheet.TrackInfo }
        Act("Delete", Icons.Filled.Delete, alarm) { deleting = true }
    }
    if (deleting) Sure(if (Account.signedIn) "Delete this track from this phone and from your account? This cannot be undone." else "Delete this track from this phone? This cannot be undone.", "Delete this track", close = { deleting = false }) {
        Shelf.delete(track); Account.removed(track)
    }
}

fun sendGpx(context: Context, tracks: List<SavedTrack>, name: String) {
    runCatching {
        val uri = Gpx.file(context, tracks, name)
        context.startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).setType("application/gpx+xml").putExtra(Intent.EXTRA_STREAM, uri).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION), null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }.onFailure { Tracking.note = "The file could not be made. Try again." }
}

// Swipe through your saved tracks along the bottom of the map; each one is drawn as it comes up.
@Composable
private fun Strip() {
    val tracks = Shelf.tracks
    val pages = rememberPagerState(1 + tracks.indexOfFirst { it.key == Shelf.shown?.key }) { tracks.size + 1 }
    LaunchedEffect(Shelf.shown?.key, tracks.size) { val want = 1 + tracks.indexOfFirst { it.key == Shelf.shown?.key }; if (want != pages.currentPage && !pages.isScrollInProgress) pages.scrollToPage(want) }
    LaunchedEffect(pages.settledPage) { val t = tracks.getOrNull(pages.settledPage - 1); if (t?.key != Shelf.shown?.key) Tracking.open(t) }
    HorizontalPager(pages, contentPadding = PaddingValues(horizontal = 14.dp), pageSpacing = 8.dp) { n ->
        val t = tracks.getOrNull(n - 1)
        Row(Modifier.fillMaxWidth().shadow(4.dp, RoundedCornerShape(14.dp)).card(14.dp).clickable(enabled = t == null && tracks.size > 1, role = Role.Button) { Tracking.open(null); Tracking.all = true }.padding(14.dp, 10.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) {
            Icon(Icons.Filled.ChevronLeft, null, tint = Look.quiet)
            Column(Modifier.weight(1f)) {
                Text(t?.name ?: "Your tracks", fontSize = 15.sp, fontWeight = FontWeight.Bold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                Small(if (t != null) two(t.miles) + " miles · " + t.clock + (if (t.marks.isEmpty()) "" else " · ${t.marks.size} marked") else if (tracks.size == 1) "1 saved. Swipe to see it on the map." else "${tracks.size} saved. Tap for all on the map, or swipe.")
            }
            Icon(Icons.Filled.ChevronRight, null, tint = Look.quiet)
        }
    }
}

// ---- screens that open over the tracker ----

@Composable
fun TracksScreen(close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri -> if (uri != null) { close(); scope.launch { Tracking.take(context, uri) } } }
    OverScreen("My tracks", close, scroll = false) {
        LazyColumn(contentPadding = PaddingValues(16.dp, 4.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            item { AccountBox("Your tracks, marked spots and photos are then saved and private to you.") }
            if (Account.signedIn && Account.note.isNotEmpty()) item { Small(Account.note) }
            if (Shelf.tracks.isEmpty()) item { Body("No tracks yet. Tap Start on the tracker, drive or walk, then tap Stop. Each track is saved here.", color = Look.quiet) }
            items(Shelf.tracks, key = { it.key }) { t ->
                Row(Modifier.fillMaxWidth().card(12.dp).clickable(role = Role.Button) { Tracking.open(t); close() }.padding(14.dp, 11.dp), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) { Text(t.name, fontSize = 16.sp, fontWeight = FontWeight.SemiBold); Small(two(t.miles) + " miles · " + t.clock + " · " + t.started("MMM d, yyyy")) }
                    Icon(Icons.Filled.ChevronRight, null, tint = Look.quiet)
                }
            }
            item {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    WideButton("Load a track from a GPX file", Icons.Filled.FileOpen, strong = false) { pick.launch(arrayOf("*/*")) }
                    if (Shelf.tracks.isNotEmpty()) WideButton("Save all my tracks as one file", Icons.Filled.Share, strong = false) { sendGpx(context, Shelf.tracks.toList(), "Campfire tracks backup") }
                    Small("Tracks from onX, Gaia GPS and other apps load here, and then save to your account like your own.")
                }
            }
        }
    }
}

@Composable
fun TrackMapScreen(close: () -> Unit) {
    var removing by remember { mutableStateOf(false) }
    OverScreen("Tracker map", close) {
        Small("Map", weight = FontWeight.SemiBold)
        Segments(listOf("street" to "Street", "sat" to "Satellite", "topo" to "Topo"), Tracking.base) { Tracking.base = it }
        Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) {
            Heading("Offline map")
            Body("Saves the USGS topo map for about 30 miles around Quartzsite on this phone, about 60 MB, for places with no signal. BLM land and the routes are saved too.")
            when {
                OfflineMap.running -> { Body("${OfflineMap.done} of ${OfflineMap.total} pieces saved", weight = FontWeight.SemiBold); WideButton("Stop saving", Icons.Filled.Close, strong = false) { OfflineMap.cancel() } }
                OfflineMap.saved -> { Body("Saved on this phone. Pick Topo above to use it.", color = Look.primary, weight = FontWeight.SemiBold); WideButton("Remove it from this phone", Icons.Filled.Delete, strong = false, tint = alarm) { removing = true } }
                else -> WideButton("Save the offline map", Icons.Filled.Download) { Tracking.base = "topo"; OfflineMap.download() }
            }
        }
        Column(Modifier.fillMaxWidth().card().padding(horizontal = 14.dp, vertical = 6.dp)) {
            for ((id, name) in listOf("mines" to "Old mines and prospects", "districts" to "Mining districts (approximate)")) Row(Modifier.fillMaxWidth().clickable(role = Role.Switch) { Tracking.extras = if (id in Tracking.extras) Tracking.extras - id else Tracking.extras + id }.padding(vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                Body(name, Modifier.weight(1f), weight = FontWeight.SemiBold)
                Switch(id in Tracking.extras, { Tracking.extras = if (it) Tracking.extras + id else Tracking.extras - id })
            }
        }
        Key("Lines on the map", routeLayers.map { Color(it.color) to it.name } + (Color(0xFF111111) to "Your track while recording (dots)"))
        Key("A saved track is colored by speed", speedNames.mapIndexed { i, n -> Look.hex(speedColors[i]) to n })
        WideButton("Show the map", Icons.Filled.Map, onClick = close)
    }
    if (removing) Sure("Remove the offline map? It takes a while and a good signal to save again.", "Remove it", close = { removing = false }) { OfflineMap.delete(); Tracking.base = "street" }
}

@Composable
private fun Key(title: String, rows: List<Pair<Color, String>>) = Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(7.dp)) {
    Text(title, fontSize = 16.sp, fontWeight = FontWeight.Bold)
    for ((c, n) in rows) Row(horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(24.dp, 6.dp).clip(CircleShape).background(c)); Body(n) }
}

@Composable
fun TrackInfoScreen(close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val track = Shelf.shown ?: return LaunchedEffect(Unit) { close() }
    var busy by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    OverScreen("Track info", close) {
        Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(9.dp)) {
            for ((k, v) in listOf("Started" to track.started("MMM d, yyyy, h:mm a"), "Distance" to two(track.miles) + " miles", "Time" to track.clock, "Top speed" to (track.maxMph?.let { two(it, 0) + " mph" } ?: ""), "Climb" to (track.climb?.let { two(it * 3.28084, 0) + " feet" } ?: ""), "Marked spots" to "${track.marks.size}"))
                if (v.isNotEmpty()) Row { Body(k, Modifier.width(120.dp), color = Look.quiet); Body(v, weight = FontWeight.SemiBold) }
        }
        for (m in track.marks) Row(Modifier.fillMaxWidth().card(12.dp).clickable(role = Role.Button) { App.sheet = Sheet.Spot(m) }.padding(12.dp), Arrangement.spacedBy(12.dp), Alignment.CenterVertically) {
            GuideIcon(if (m.photo != null) "photo" else "find", Color(0xFF7B3FB5), 30.dp); Body(m.name, Modifier.weight(1f), weight = FontWeight.SemiBold); Icon(Icons.Filled.ChevronRight, null, tint = Look.quiet)
        }
        Heading("Share on the web")
        if (!Account.signedIn) { AccountBox("Sign in first: the link shows the copy kept in your account.") }
        else if (Tracking.link.isNotEmpty()) {
            WideButton("Send the link", Icons.Filled.Share) { context.share(Tracking.link) }
            WideButton("Stop sharing", Icons.Filled.LinkOff, strong = false, tint = alarm) { scope.launch { Account.share(track, false); Tracking.link = "" } }
            Small("Anyone with the link sees this track, its marked spots and photos on a map. Stop sharing turns the link off.")
        } else {
            WideButton(if (busy) "Making the link…" else "Share a link to this track", Icons.Filled.Link, enabled = !busy) {
                scope.launch {
                    busy = true
                    Account.runSync()          // the website can only show a track it holds
                    Tracking.link = Account.share(track, true).orEmpty()
                    note = if (Tracking.link.isEmpty()) "The link could not be made. Check your signal and try again." else ""
                    busy = false
                }
            }
            Small(note.ifEmpty { "Makes a private link that shows this track on a map. Only people you send it to can open it." }, color = if (note.isEmpty()) Look.quiet else alarm)
        }
    }
}

@Composable
fun RenameScreen(close: () -> Unit) {
    val track = Shelf.shown ?: return LaunchedEffect(Unit) { close() }
    var name by remember { mutableStateOf(track.title.orEmpty()) }
    OverScreen("Name this track", close) {
        TypeBox("Name", name, { name = it })
        WideButton("Save", Icons.Filled.Check) { Shelf.save(track.copy(title = name.trim().ifEmpty { null }, edited = SavedTrack.now())); Account.sync(); close() }
    }
}

// Shrinks a picture so its long side is at most this many points, turned the right way up. Null when it cannot be read.
fun shrink(context: Context, uri: Uri, side: Int, quality: Int): ByteArray? = runCatching {
    val bitmap = if (Build.VERSION.SDK_INT >= 28) ImageDecoder.decodeBitmap(ImageDecoder.createSource(context.contentResolver, uri)) { d, info, _ ->
        d.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
        val k = min(1.0, side / max(info.size.width, info.size.height).toDouble())
        d.setTargetSize(max(1, (info.size.width * k).toInt()), max(1, (info.size.height * k).toInt()))
    } else {
        val whole = context.contentResolver.openInputStream(uri)!!.use { BitmapFactory.decodeStream(it) }
        val k = min(1.0, side / max(whole.width, whole.height).toDouble())
        Bitmap.createScaledBitmap(whole, max(1, (whole.width * k).toInt()), max(1, (whole.height * k).toInt()), true)
    }
    ByteArrayOutputStream().also { bitmap.compress(Bitmap.CompressFormat.JPEG, quality, it) }.toByteArray()
}.getOrNull()

// Names a spot on the track, with a photo if you want one.
@Composable
fun MarkScreen(camera: Boolean, close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var name by remember { mutableStateOf("") }
    var shot by remember { mutableStateOf<Uri?>(null) }
    var count by remember { mutableIntStateOf(0) }
    var note by remember { mutableStateOf("") }
    val target = remember { FileProvider.getUriForFile(context, context.packageName + ".files", File(File(context.cacheDir, "share").apply { mkdirs() }, "spot.jpg")) }
    val take = rememberLauncherForActivityResult(ActivityResultContracts.TakePicture()) { ok -> if (ok) { shot = target; count++ } }
    fun shoot() { runCatching { take.launch(target) }.onFailure { note = "This phone has no camera app." } }
    LaunchedEffect(Unit) { if (camera) shoot() }
    OverScreen("Mark this spot", close) {
        TypeBox("Name of this spot", name, { name = it })
        Small("Like: Gate, or Camp")
        if (shot != null) key(count) { AsyncImage(coil.request.ImageRequest.Builder(context).data(shot).memoryCacheKey("spot$count").diskCacheKey("spot$count").build(), "Your photo", Modifier.fillMaxWidth().heightIn(max = 260.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Fit) }
        WideButton(if (shot == null) "Take a photo" else "Take it again", Icons.Filled.PhotoCamera, strong = false) { shoot() }
        WideButton("Save this spot", Icons.Filled.Check) {
            scope.launch {
                val file = shot?.let { uri -> withContext(Dispatchers.IO) { shrink(context, uri, 1600, 75)?.let { data -> (UUID.randomUUID().toString().uppercase() + ".jpg").also { File(Shelf.photos, it).writeBytes(data) } } } }
                if (Recorder.mark(name, file)) close() else note = "The phone has no position yet. Wait a moment under an open sky, then save again."
            }
        }
        Small("Saved with your track at the place you are standing now.")
        if (note.isNotEmpty()) Small(note, color = alarm, weight = FontWeight.SemiBold)
    }
}

// A marked spot opened from the map: its name, its photo and where it is.
@Composable
fun SpotScreen(mark: TrackMark, close: () -> Unit) {
    val context = LocalContext.current
    OverScreen(mark.name, close) {
        mark.photo?.let { AsyncImage(File(Shelf.photos, it), mark.name, Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.FillWidth) }
        Body(two(mark.lat, 5) + ", " + two(mark.lon, 5), color = Look.quiet)
        WideButton("Directions", Icons.Filled.Directions) { context.directions("${mark.lat},${mark.lon}") }
    }
}

// For the build's own pictures only: the longest known off-road track, with made-up times and heights.
private fun demoTrack() {
    val raw = MapKit.trails ?: return
    val line = org.json.JSONObject(raw).objects("features").filter { it.optJSONObject("properties")?.str("k") == "off" }.maxByOrNull { it.getJSONObject("geometry").getJSONArray("coordinates").length() } ?: return
    val at = line.getJSONObject("geometry").getJSONArray("coordinates").arrays().map { it.numbers() }
    var t = 1_798_000_000.0; var meters = 0.0
    val pts = at.mapIndexed { i, p ->
        if (i > 0) { val d = gap(at[i - 1][1], at[i - 1][0], p[1], p[0]); meters += d; t += max(0.5, d / (7 + 4 * kotlin.math.sin(i / 9.0))) }
        doubleArrayOf(p[1], p[0], 320 + 60 * kotlin.math.sin(i / 25.0) + i * 0.2, t)
    }
    val track = SavedTrack("demo", 1_798_000_000.0 - SavedTrack.EPOCH, meters, t - 1_798_000_000.0, pts, listOf(TrackMark("m", pts[pts.size / 3][0], pts[pts.size / 3][1], "Good lunch spot", t)))
    Tracking.open(track)
    if (App.demo == "replay") App.sheet = Sheet.Replay(track)
}
