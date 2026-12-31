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
}

// Where the person is in the app, kept while the screen turns or the phone switches away and back.
object App {
    var tab by mutableStateOf("guide")
    var guide by mutableStateOf<Guide?>(null)
    var failed by mutableStateOf(false)
    var sheet by mutableStateOf<Sheet?>(null)
    val path = mutableStateListOf<String>()        // the guide pages open, newest last
    var search by mutableStateOf("")
    var eventsPart by mutableStateOf("shows")
    var askLand by mutableIntStateOf(0)            // another tab's "Am I on BLM land?" was pressed
    var demo by mutableStateOf("")                                  // the build's own screenshots open a screen straight away

    fun land() { sheet = null; tab = "map"; askLand++ }
    fun calendar() { eventsPart = "calendar"; tab = "shows" }
    fun page(id: String) { if (id == "events") tab = "shows" else { tab = "guide"; path.remove(id); path.add(id) } }
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge(SystemBarStyle.light(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT), SystemBarStyle.light(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT))
        super.onCreate(savedInstanceState)
        MapKit.prepare(this)
        demo(intent)
        setContent {
            MaterialTheme(colorScheme = lightColorScheme(primary = Look.primary, secondary = Look.accent, background = Look.page, surface = Look.card, onSurface = Look.ink, onBackground = Look.ink)) {
                CompositionLocalProvider(LocalContentColor provides Look.ink, LocalTextStyle provides TextStyle(letterSpacing = 0.sp)) { Root() }
            }
        }
    }
    override fun onNewIntent(intent: Intent) { super.onNewIntent(intent); demo(intent) }

    private fun demo(intent: Intent?) {
        val ask = intent?.getStringExtra("demo") ?: return
        App.demo = ask
        App.sheet = null; App.path.clear(); App.search = ""
        when (ask) {
            "shows", "alerts", "map", "track", "guide" -> App.tab = ask
            "calendar" -> App.calendar()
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
            NavigationBar(containerColor = Look.card) {
                for ((id, name, icon) in listOf(Triple("guide", "Guide", Icons.AutoMirrored.Filled.MenuBook), Triple("shows", "Events", Icons.Filled.LocalFireDepartment), Triple("alerts", "Alerts", Icons.Filled.Notifications),
                    Triple("map", "Map", Icons.Filled.Map), Triple("track", "Tracker", Icons.Filled.Route))) {
                    NavigationBarItem(App.tab == id, { if (App.tab == id && id == "guide") App.path.clear(); App.tab = id }, { Icon(icon, null) },
                        label = { Text(name, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, maxLines = 1) },
                        colors = NavigationBarItemDefaults.colors(selectedIconColor = Color.White, indicatorColor = Look.primary, selectedTextColor = Look.primary))
                }
            }
        }) { room ->
            Box(Modifier.fillMaxSize().padding(room).statusBarsPadding()) {
                when (App.tab) {
                    "shows" -> EventsScreen()
                    "alerts" -> AlertsScreen()
                    "map" -> MapScreen()
                    "track" -> TrackerSoon()
                    else -> GuideScreen()
                }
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
        }
    }
}

suspend fun refreshGuide(context: android.content.Context) {
    runCatching { Site.freshGuide(context) }.onSuccess { App.guide = it; App.failed = false }.onFailure { App.failed = App.guide == null }
}

// The tracker is the next part to be built.
@Composable
fun TrackerSoon() {
    Column(Modifier.fillMaxSize().padding(16.dp), Arrangement.spacedBy(12.dp)) {
        DesertBanner("Off-road tracker", "Record your ride and find your way back")
        Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(6.dp)) {
            Heading("Coming in the next test version")
            Body("Recording with the screen off, saved tracks and maps that work with no signal are being built now.")
        }
    }
}
