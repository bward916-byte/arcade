package com.brianward.blythelocal

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.isImeVisible
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Business
import androidx.compose.material.icons.filled.Explore
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.LocalOffer
import androidx.compose.material3.Icon
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.launch

// A screen opened on top of a tab.
sealed class Screen {
    data class StoryPage(val id: String) : Screen()
    data class ListingPage(val id: String) : Screen()
    object AccountPage : Screen()
    object PostPage : Screen()
    object MessagesPage : Screen()
    data class ChatPage(val thread: String, val title: String, val listing: String = "", val to: String = "", val post: String = "") : Screen()
    data class PersonPage(val name: String) : Screen()
    object ListingFormPage : Screen()
    object EventFormPage : Screen()
    object MyListingsPage : Screen()
}

// Which tab is showing and what is opened on top of it.
class Nav {
    var tab by mutableIntStateOf(0)   // 0 Feed, 1 Market, 2 Directory, 3 Explore, 4 History
    val stack = mutableStateListOf<Screen>()
    fun open(screen: Screen) { stack.add(screen) }
    fun back() { if (stack.isNotEmpty()) stack.removeAt(stack.size - 1) }
    // Tapping a tab always shows its first screen.
    fun go(to: Int) { stack.clear(); tab = to }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun AppRoot(demo: String) {
    val nav = remember {
        Nav().apply {
            when (demo) {
                "market" -> tab = 1
                "directory" -> tab = 2
                "explore" -> tab = 3
                "history" -> tab = 4
                "account" -> open(Screen.AccountPage)
                "listing" -> open(Screen.ListingFormPage)
                "event" -> open(Screen.EventFormPage)
                "post" -> open(Screen.PostPage)
            }
        }
    }
    val feedList = rememberLazyListState()
    val marketList = rememberLazyListState()
    LaunchedEffect(Unit) { Store.load() }
    // The envelope's count is checked now and then while the app is open.
    LaunchedEffect(Account.key) { while (true) { Store.checkMail(); kotlinx.coroutines.delay(60000) } }
    // The first story opened by itself, for the build machine's picture of a story page.
    LaunchedEffect(demo, Store.news.size) {
        if (demo == "story" && nav.stack.isEmpty()) Store.news.firstOrNull { it.body.isNotEmpty() }?.let { nav.open(Screen.StoryPage(it.id)) }
    }
    BackHandler(enabled = nav.stack.isNotEmpty()) { nav.back() }

    Column(Modifier.fillMaxSize().background(Look.page).windowInsetsPadding(WindowInsets.safeDrawing)) {
        Box(Modifier.weight(1f).fillMaxWidth()) {
            val top = nav.stack.lastOrNull()
            when {
                top is Screen.StoryPage -> StoryScreen(top.id, nav)
                top is Screen.ListingPage -> ListingScreen(top.id, nav)
                top is Screen.AccountPage -> AccountScreen(nav)
                top is Screen.PostPage -> PostScreen(nav)
                top is Screen.MessagesPage -> MessagesScreen(nav)
                top is Screen.ChatPage -> ChatScreen(top, nav)
                top is Screen.ListingFormPage -> ListingFormScreen(nav)
                top is Screen.EventFormPage -> EventFormScreen(nav)
                top is Screen.MyListingsPage -> MyListingsScreen(nav)
                top is Screen.PersonPage -> PersonScreen(top.name, nav)
                nav.tab == 0 -> FeedScreen(nav, feedList)
                nav.tab == 1 -> MarketScreen(nav, marketList)
                nav.tab == 2 -> WebTab("services")
                nav.tab == 3 -> WebTab("explore")
                else -> WebTab("history")
            }
        }
        // With the keyboard up the bar would sit on top of the form, so it steps aside.
        if (!WindowInsets.isImeVisible) TabBar(nav)
    }
}

// The bar along the bottom: the five sections, with the plus button beside them.
@Composable
fun TabBar(nav: Nav) {
    Row(Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        Surface(Modifier.weight(1f), shape = RoundedCornerShape(50), color = Look.card, border = BorderStroke(1.dp, Look.line), shadowElevation = 6.dp) {
            Row(Modifier.padding(horizontal = 4.dp, vertical = 6.dp)) {
                TabItem(nav, 0, "Feed", Icons.Filled.Home, Modifier.weight(1f))
                TabItem(nav, 1, "Market", Icons.Filled.LocalOffer, Modifier.weight(1f))
                TabItem(nav, 2, "Directory", Icons.Filled.Business, Modifier.weight(1f))
                TabItem(nav, 3, "Explore", Icons.Filled.Explore, Modifier.weight(1f))
                TabItem(nav, 4, "History", Icons.Filled.History, Modifier.weight(1f))
            }
        }
        Surface(onClick = { nav.open(if (Account.signedIn) Screen.PostPage else Screen.AccountPage) }, shape = CircleShape, color = Look.green, shadowElevation = 6.dp, modifier = Modifier.size(58.dp)) {
            Box(contentAlignment = Alignment.Center) { Icon(Icons.Filled.Add, contentDescription = "Post something", tint = Color.White, modifier = Modifier.size(30.dp)) }
        }
    }
}

@Composable
private fun TabItem(nav: Nav, to: Int, title: String, icon: ImageVector, modifier: Modifier) {
    val on = nav.tab == to && nav.stack.isEmpty()
    Surface(onClick = { nav.go(to) }, modifier = modifier.heightIn(min = 48.dp), shape = RoundedCornerShape(50), color = if (on) Look.green.copy(alpha = 0.12f) else Color.Transparent) {
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center, modifier = Modifier.padding(vertical = 5.dp)) {
            Icon(icon, contentDescription = null, tint = if (on) Look.green else Look.soft, modifier = Modifier.size(20.dp))
            Text(tr(title), fontSize = 10.sp, fontWeight = if (on) FontWeight.Bold else FontWeight.SemiBold, color = if (on) Look.green else Look.soft, maxLines = 1, overflow = TextOverflow.Clip)
        }
    }
}

// The line across the top of an opened screen: a filled back button and the screen's name.
@Composable
fun TopLine(title: String, nav: Nav) {
    Row(Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
        Surface(onClick = { nav.back() }, shape = CircleShape, color = Look.grey, modifier = Modifier.size(44.dp)) {
            Box(contentAlignment = Alignment.Center) { Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back", tint = Look.ink) }
        }
        Text(tr(title), color = Look.ink, fontWeight = FontWeight.Bold, fontSize = 18.sp, maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.padding(start = 12.dp))
    }
}

@Composable
fun Refresher(force: Boolean = true): () -> Unit {
    val scope = rememberCoroutineScope()
    return { scope.launch { Store.load(force) } }
}
