package com.brianward.quartzsitecampfire

import android.content.Context
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.widget.MediaController
import android.widget.VideoView
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import coil.compose.AsyncImage
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale

// Quartzsite Now: pictures and short videos campers took around town.
data class AlbumPic(val id: String, val photo: String, val caption: String, val name: String, val waiting: String, val mine: Boolean, val video: Boolean, val ts: Long) {
    val from get() = if (name.isEmpty()) "From a camper" else "From $name"
    val day: String get() {
        if (ts <= 0) return ""
        val on = Instant.ofEpochMilli(ts).atZone(ZoneId.systemDefault()).toLocalDate(); val today = LocalDate.now()
        return if (on == today) "Today" else if (on == today.minusDays(1)) "Yesterday" else on.format(DateTimeFormatter.ofPattern(if (on.year == today.year) "EEE, MMM d" else "MMM d, yyyy", Locale.US))
    }
}

private suspend fun album() = JSONArray(Site.fetch("/api/album/list", JSONObject().put("keys", JSONArray(Memory.map("albumKeys").values)).put("videos", true).toString())).objects().mapNotNull { r ->
    r.optJSONObject("data")?.takeIf { it.str("photo").isNotEmpty() }?.let { AlbumPic(r.str("id"), it.str("photo"), it.str("caption"), it.str("name"), it.str("waiting"), r.optBoolean("mine"), it.optBoolean("video"), it.optLong("ts")) }
}

@Composable
fun AlbumSection() {
    val scope = rememberCoroutineScope()
    var pics by remember { mutableStateOf<List<AlbumPic>?>(null) }
    var failed by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var hidden by remember { mutableStateOf(Memory.list("albumHidden")) }
    var removing by remember { mutableStateOf<AlbumPic?>(null) }
    suspend fun load() { runCatching { album() }.onSuccess { pics = it; failed = false }.onFailure { failed = true } }
    LaunchedEffect(App.sheet == null) { if (App.sheet == null) load() }
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        WideButton("Add a photo or video", Icons.Filled.AddAPhoto) { App.sheet = Sheet.AddPhoto }
        Small("What it looks like out here right now: the crowds, the lines, the weather, the sunsets. Every picture shows the day it was posted. No account needed.")
        if (note.isNotEmpty()) Small(note, color = Look.primary, weight = FontWeight.SemiBold)
        val shown = pics?.filter { it.id !in hidden }
        if (shown == null) Waiting(failed, "Photos need a signal to load.") else if (shown.isEmpty()) Body("No photos yet. Be the first to add one.", color = Look.quiet)
        for (p in shown.orEmpty()) key(p.id) {
            Column(Modifier.fillMaxWidth().card()) {
                if (p.waiting.isNotEmpty()) Row(Modifier.padding(14.dp, 14.dp, 14.dp, 0.dp), Arrangement.spacedBy(10.dp), Alignment.CenterVertically) { Icon(Icons.Filled.HourglassTop, null, tint = Look.accent); Small(if (p.video) "Your video is in. It shows here once the owner has looked at it." else "Your photo is in. It shows here once it has been checked.") }
                else Box(Modifier.fillMaxWidth().height(250.dp).background(Color(0x22888888)).clickable(role = Role.Button) { App.sheet = Sheet.Photo(p) }, Alignment.Center) {
                    if (p.video) Box(Modifier.size(64.dp).clip(CircleShape).background(Look.primary), Alignment.Center) { Icon(Icons.Filled.PlayArrow, "Play the video", Modifier.size(40.dp), tint = Color.White) }
                    else AsyncImage(Site.photo(p.photo), p.caption, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
                }
                Column(Modifier.padding(14.dp), Arrangement.spacedBy(6.dp)) {
                    if (p.day.isNotEmpty()) Small(p.day, color = Look.primary, weight = FontWeight.Bold)
                    Body(p.caption, weight = FontWeight.SemiBold)
                    Small(p.from)
                    if (p.mine) WideButton(if (p.video) "Remove my video" else "Remove my photo", Icons.Filled.Delete, Modifier, strong = false, tint = alarm) { removing = p }
                    else WideButton("Report", Icons.Filled.Flag, Modifier, strong = false, tint = alarm) {
                        Memory.keep("albumHidden", Memory.list("albumHidden") + p.id); hidden = Memory.list("albumHidden"); note = "Reported, and hidden on this phone. The owner will look at it within 24 hours. Thank you."
                        scope.launch { runCatching { Site.post("/api/album/${p.id}/report") } }
                    }
                }
            }
        }
    }
    removing?.let { p -> Sure("Remove this from the album? This cannot be undone.", "Remove it", close = { removing = null }) { scope.launch { runCatching { Site.post("/api/album/${p.id}/mine", "key" to Memory.map("albumKeys")[p.id].orEmpty()) }; load() } } }
}

@Composable
fun PhotoScreen(pic: AlbumPic, close: () -> Unit) = OverScreen(pic.day.ifEmpty { "Photo" }, close) {
    if (pic.video) AndroidView({ c -> VideoView(c).apply { setVideoURI(Uri.parse(Site.photo(pic.photo))); setMediaController(MediaController(c).also { it.setAnchorView(this) }); setOnPreparedListener { start() } } }, Modifier.fillMaxWidth().height(420.dp), onRelease = { it.stopPlayback() })
    else AsyncImage(Site.photo(pic.photo), pic.caption, Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.FillWidth)
    Text(pic.caption, fontSize = 18.sp, fontWeight = FontWeight.Bold)
    Small(pic.from)
}

// A video must be short and small enough to send. Returns the video, or what is wrong with it.
private fun readVideo(context: Context, uri: Uri): Pair<ByteArray?, String> {
    val seconds = runCatching { MediaMetadataRetriever().let { r -> r.setDataSource(context, uri); val ms = r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLong() ?: 0; r.release(); ms / 1000 } }.getOrNull() ?: return null to "That video could not be read. Try another."
    if (seconds > 31) return null to "That video is $seconds seconds long. Keep it to 30 seconds or less."
    val size = runCatching { context.contentResolver.openAssetFileDescriptor(uri, "r")?.use { it.length } }.getOrNull() ?: 0
    if (size > 25L * 1024 * 1024) return null to "That video is too large to send. Try a shorter one."
    val data = runCatching { context.contentResolver.openInputStream(uri)?.use { it.readBytes() } }.getOrNull() ?: return null to "That video could not be read. Try another."
    return if (data.size > 25 * 1024 * 1024) null to "That video is too large to send. Try a shorter one." else data to ""
}

// Choose a picture, add a caption and, if you like, your name.
@Composable
fun AddPhotoScreen(close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val focus = LocalFocusManager.current
    val terms = rememberTerms()
    var data by remember { mutableStateOf<ByteArray?>(null) }
    var video by remember { mutableStateOf(false) }
    var caption by remember { mutableStateOf("") }
    var name by remember { mutableStateOf(Memory["askName"]) }
    var busy by remember { mutableStateOf("") }
    var note by remember { mutableStateOf("") }
    var done by remember { mutableStateOf(false) }
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        if (uri != null) scope.launch {
            busy = "Getting it ready…"; note = ""; data = null
            video = context.contentResolver.getType(uri).orEmpty().startsWith("video")
            if (video) withContext(Dispatchers.IO) { readVideo(context, uri) }.let { data = it.first; note = it.second }
            else { data = withContext(Dispatchers.IO) { shrink(context, uri, 1600, 80) }; if (data == null) note = "That photo could not be read. Try another." }
            busy = ""
        }
    }
    OverScreen("Add a photo or video", close) {
        if (done) { Heading("Thank you"); Body("It shows to everyone once it has been checked."); WideButton("Done", Icons.Filled.Check, onClick = close); return@OverScreen }
        if (data != null && !video) AsyncImage(data, "Your photo", Modifier.fillMaxWidth().heightIn(max = 260.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Fit)
        if (data != null && video) Body("Video ready to add", color = Look.primary, weight = FontWeight.SemiBold)
        WideButton(if (data == null) "Choose a photo or video" else "Choose a different one", Icons.Filled.PhotoLibrary, strong = data == null) { pick.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageAndVideo)) }
        TypeBox("A few words about it", caption, { caption = it.take(140) }, wrong = note.startsWith("Add a few")); Small("Like: Sunset from Dome Rock")
        TypeBox("Your name (optional)", name, { name = it.take(40) })
        Small("Photos and videos taken around Quartzsite, please. Videos can be up to 30 seconds. Each one is checked before others see it.")
        TermsLine("adding a photo")
        if (note.isNotEmpty()) Small(note, color = alarm, weight = FontWeight.SemiBold)
        WideButton(busy.ifEmpty { if (video) "Add my video" else "Add my photo" }, Icons.Filled.Check, enabled = busy.isEmpty()) {
            focus.clearFocus()
            val d = data
            if (d == null) note = "Choose a photo or video first." else if (caption.trim().length < 3) note = "Add a few words about the picture." else terms { scope.launch {
                busy = "Adding…"; note = ""
                runCatching { Site.post("/api/album", "photo" to Site.upload(d, video), "caption" to caption.trim(), "name" to name.trim()) }.onSuccess { if (it.str("id").isNotEmpty()) Memory.put("albumKeys", it.str("id"), it.str("key")); Memory["askName"] = name.trim(); done = true }.onFailure { note = (it as? SiteError)?.message ?: "That did not go through. Try again." }
                busy = ""
            } }
        }
    }
}
