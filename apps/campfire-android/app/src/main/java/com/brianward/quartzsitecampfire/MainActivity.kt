package com.brianward.quartzsitecampfire

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.MenuBook
import androidx.compose.material.icons.filled.LocalFireDepartment
import androidx.compose.material.icons.filled.Map
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Route
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.lifecycleScope
import kotlinx.coroutines.launch

// What can open over the tabs.
sealed interface Sheet {
    data object About : Sheet
    data object Compare : Sheet
    data object Suggest : Sheet
    data object Late : Sheet
    data object Layers : Sheet
    data object PlaceList : Sheet
    data class Cams(val cams: List<Cam>) : Sheet
    data class OldMine(val mine: Mine) : Sheet
    data object Account : Sheet
    data object MyAds : Sheet
    data object Find : Sheet
    data object Tracks : Sheet
    data object TrackMap : Sheet
    data object TrackInfo : Sheet
    data object Rename : Sheet
    data class Mark(val camera: Boolean) : Sheet
    data class Spot(val mark: TrackMark) : Sheet
    data class Replay(val track: SavedTrack) : Sheet
    data class Gather(val id: String, val confirm: Boolean = false) : Sheet
    data class Host(val kind: String) : Sheet
    data class Questions(val waiting: Boolean) : Sheet
    data object Helpers : Sheet
    data object PostService : Sheet
    data class EditAd(val ad: MyAd) : Sheet
    data object AddPhoto : Sheet
    data class Photo(val pic: AlbumPic) : Sheet
}

// Where the person is in the app, kept while the screen turns or the phone switches away and back.
object App {
    var tab by mutableStateOf("guide")
    var guide by mutableStateOf<Guide?>(null)
    var failed by mutableStateOf(false)
    private val sheets = mutableStateListOf<Sheet>()      // the screens open over the tabs, newest last
    var sheet: Sheet?                                     // opening one puts it on top; null closes the top one
        get() = sheets.lastOrNull()
        set(v) { if (v != null) sheets.add(v) else if (sheets.isNotEmpty()) sheets.removeAt(sheets.lastIndex) }
    fun closeAll() = sheets.clear()
    val path = mutableStateListOf<String>()        // the guide pages open, newest last
    var search by mutableStateOf("")
    var eventsPart by mutableStateOf("gather")
    var askLand by mutableIntStateOf(0)            // another tab's "Am I on BLM land?" was pressed
    var demo by mutableStateOf("")                                  // the build's own screenshots open a screen straight away

    fun land() { closeAll(); tab = "map"; askLand++ }
    fun calendar() { eventsPart = "calendar"; tab = "shows" }
    fun page(id: String) { if (id == "events") tab = "shows" else { tab = "guide"; path.remove(id); path.add(id) } }
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge(SystemBarStyle.light(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT), SystemBarStyle.light(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT))
        super.onCreate(savedInstanceState)
        Memory.prepare(this)
        Account.prepare()
        OfflineMap.prepare(this)
        MapKit.prepare(this)
        Parcels.prepare(this)
        Shelf.prepare(this)
        demo(intent)
        setContent {
            MaterialTheme(colorScheme = lightColorScheme(primary = Look.primary, secondary = Look.accent, background = Look.page, surface = Look.card, onSurface = Look.ink, onBackground = Look.ink)) {
                CompositionLocalProvider(LocalContentColor provides Look.ink, LocalTextStyle provides TextStyle(letterSpacing = 0.sp)) { Root() }
            }
        }
    }
    override fun onNewIntent(intent: Intent) { super.onNewIntent(intent); demo(intent) }

    private fun demo(intent: Intent?) {
        if (intent?.getStringExtra("open") == "track") App.tab = "track"       // the recording notification was tapped
        if (intent?.action == Intent.ACTION_VIEW) intent.data?.let { u -> if (u.scheme == "https") linkedGather(u)?.let { App.sheet = it } }
        if (intent?.action == Intent.ACTION_VIEW) intent.data?.takeIf { it.scheme == "content" }?.let { uri -> App.tab = "track"; lifecycleScope.launch { Tracking.take(this@MainActivity, uri) } }
        val ask = intent?.getStringExtra("demo") ?: return
        App.demo = ask
        App.closeAll(); App.path.clear(); App.search = ""
        when (ask) {
            "alerts", "map", "track", "guide" -> App.tab = ask
            "replay" -> App.tab = "track"
            "record" -> { App.tab = "track"; if (!Recorder.recording) Recorder.start(this) }
            "record.stop" -> { App.tab = "track"; Recorder.stop(this)?.let { Shelf.save(it); Tracking.open(it) } }
            "topo" -> { App.tab = "track"; Tracking.base = "topo" }
            "trackmap" -> { App.tab = "track"; App.sheet = Sheet.TrackMap }
            "account" -> App.sheet = Sheet.Account
            "find" -> { App.tab = "map"; App.sheet = Sheet.Find }
            "address" -> { App.tab = "map"; MapKit.satellite = false; MapKit.found = FoundPlace("575 W Main St", "Quartzsite", 33.66799, -114.21582) }
            "far" -> { App.tab = "map"; Parcels.picked = null; MapKit.focus = Pin("", 34.6, -114.2, "far", "", "", "", "") }
            "shows", "gather" -> { App.tab = "shows"; App.eventsPart = ask }
            "calendar" -> App.calendar()
            "host" -> App.sheet = Sheet.Host("ask")
            "host.map" -> App.sheet = Sheet.Host("ask")
            "guest" -> App.sheet = Sheet.Gather("demo-guest")
            "hosting" -> App.sheet = Sheet.Gather("demo-host")
            "questions" -> App.sheet = Sheet.Questions(false)
            "helpers" -> App.sheet = Sheet.Helpers
            "postservice" -> App.sheet = Sheet.PostService
            "addphoto" -> App.sheet = Sheet.AddPhoto
            "land" -> App.land()
            "layers" -> { App.tab = "map"; App.sheet = Sheet.Layers }
            "about" -> App.sheet = Sheet.About
            "compare" -> App.sheet = Sheet.Compare
            "suggest" -> App.sheet = Sheet.Suggest
            "late" -> App.sheet = Sheet.Late
            "search" -> { App.tab = "guide"; App.search = "calamari" }
            "map.sat" -> { MapKit.satellite = true; App.tab = "map" }
            "map.routes" -> { MapKit.satellite = false; MapKit.keepRoutes(setOf("blm", "off", "hike")); MapKit.keepExtras(setOf("mines")); App.tab = "map" }
            else -> if (ask.startsWith("map")) App.tab = "map" else App.page(ask.substringBefore('.'))
        }
    }
}

@Composable
fun Root() {
    val context = LocalContext.current
    LaunchedEffect(Unit) {
        if (App.guide == null) App.guide = Site.savedGuide(context)
        refreshGuide(context)
    }
    BackHandler(App.sheet != null || App.path.isNotEmpty() && App.tab == "guide" || App.tab != "guide") {
        when {
            App.sheet != null -> App.sheet = null
            App.tab == "guide" -> App.path.removeAt(App.path.lastIndex)
            else -> App.tab = "guide"
        }
    }
    Box(Modifier.fillMaxSize().background(Look.page)) {
        Scaffold(containerColor = Look.page, contentWindowInsets = WindowInsets(0), bottomBar = {
            if (!Tracking.hideBars) NavigationBar(containerColor = Look.card) {
                for ((id, name, icon) in listOf(Triple("guide", "Guide", Icons.AutoMirrored.Filled.MenuBook), Triple("shows", "Events", Icons.Filled.LocalFireDepartment), Triple("alerts", "Alerts", Icons.Filled.Notifications),
                    Triple("map", "Map", Icons.Filled.Map), Triple("track", "Tracker", Icons.Filled.Route))) {
                    NavigationBarItem(App.tab == id, { if (App.tab == id && id == "guide") App.path.clear(); App.tab = id }, { Icon(icon, null) },
                        label = { Text(name, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, maxLines = 1) },
                        colors = NavigationBarItemDefaults.colors(selectedIconColor = Color.White, indicatorColor = Look.primary, selectedTextColor = Look.primary))
                }
            }
        }) { room ->
            Column(Modifier.fillMaxSize().padding(room).statusBarsPadding()) {
                AskingStrip()
                Box(Modifier.weight(1f)) { when (App.tab) {
                    "shows" -> EventsScreen()
                    "alerts" -> AlertsScreen()
                    "map" -> MapScreen()
                    "track" -> TrackerScreen()
                    else -> GuideScreen()
                } }
            }
        }
        val close = { App.sheet = null }
        when (val s = App.sheet) {
            null -> {}
            Sheet.About -> AboutScreen(close)
            Sheet.Compare -> CompareScreen(close)
            Sheet.Suggest -> SuggestScreen(close)
            Sheet.Late -> LateScreen(close)
            Sheet.Layers -> LayersScreen(close)
            Sheet.PlaceList -> PlaceListScreen(close)
            is Sheet.Cams -> CamsScreen(s.cams, close)
            is Sheet.OldMine -> MineScreen(s.mine, close)
            Sheet.Account -> AccountScreen(close)
            Sheet.MyAds -> MyAdsScreen(close)
            is Sheet.Gather -> GatherScreen(s.id, s.confirm, close)
            is Sheet.Host -> HostScreen(s.kind, close)
            is Sheet.Questions -> QuestionsScreen(s.waiting, close)
            Sheet.Helpers -> HelpersScreen(close)
            Sheet.PostService -> PostServiceScreen(close)
            is Sheet.EditAd -> EditAdScreen(s.ad, close)
            Sheet.AddPhoto -> AddPhotoScreen(close)
            is Sheet.Photo -> PhotoScreen(s.pic, close)
            Sheet.Find -> FindScreen(close)
            Sheet.Tracks -> TracksScreen(close)
            Sheet.TrackMap -> TrackMapScreen(close)
            Sheet.TrackInfo -> TrackInfoScreen(close)
            Sheet.Rename -> RenameScreen(close)
            is Sheet.Mark -> MarkScreen(s.camera, close)
            is Sheet.Spot -> SpotScreen(s.mark, close)
            is Sheet.Replay -> ReplayScreen(s.track, close)
        }
    }
}

suspend fun refreshGuide(context: android.content.Context) {
    runCatching { Site.freshGuide(context) }.onSuccess { App.guide = it; App.failed = false }.onFailure { App.failed = App.guide == null }
}

