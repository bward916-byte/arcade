package com.brianward.quartzsitecampfire

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.time.LocalTime
import java.time.format.DateTimeFormatter
import java.util.Locale

val alarm = Color(0xFFC62828)

// The small things this phone remembers: names typed into forms, keys to its own posts, and so on.
object Memory {
    lateinit var store: SharedPreferences
        private set
    fun prepare(context: Context) { store = context.applicationContext.getSharedPreferences("campfire", Context.MODE_PRIVATE) }
    operator fun get(key: String): String = store.getString(key, "") ?: ""
    operator fun set(key: String, value: String) = store.edit().putString(key, value).apply()
    fun on(key: String) = store.getBoolean(key, false)
    fun turn(key: String, on: Boolean) = store.edit().putBoolean(key, on).apply()
    fun list(key: String): Set<String> = store.getStringSet(key, emptySet())?.toSet() ?: emptySet()
    fun keep(key: String, value: Set<String>) = store.edit().putStringSet(key, value).apply()
    fun map(key: String): Map<String, String> = runCatching { JSONObject(this[key]).let { o -> o.keys().asSequence().associateWith { o.str(it) } } }.getOrDefault(emptyMap())
    fun put(key: String, id: String, value: String) { this[key] = JSONObject((if (value.isEmpty()) map(key) - id else map(key) + (id to value)) as Map<*, *>).toString() }
}

// The one account: an email address and a 6-digit code, no password. Signed in, tracks and their photos are also kept on the
// site, private to you, and posts can be changed from any phone.
object Account {
    var email by mutableStateOf("")
        private set
    var key by mutableStateOf("")
        private set
    var busy by mutableStateOf(false)
        private set
    var note by mutableStateOf("")
    var dropped by mutableStateOf(false)          // the site no longer knows this phone's sign-in, so the person is told
        private set
    val signedIn get() = key.isNotEmpty()
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    fun prepare() { email = Memory["acctEmail"]; key = Memory["acctKey"]; dropped = Memory.on("acctDropped") }
    private fun hold(address: String, k: String, lost: Boolean = false) {
        email = address; key = k; dropped = lost
        Memory["acctEmail"] = address; Memory["acctKey"] = k; Memory.turn("acctDropped", lost)
    }

    private class Answer(val code: Int, val data: ByteArray) { val text get() = String(data) }

    private suspend fun call(method: String, path: String, body: ByteArray? = null, type: String = "application/json"): Answer? {
        val sent = key
        val got = withContext(Dispatchers.IO) {
            runCatching {
                val con = URL(Site.BASE + path).openConnection() as HttpURLConnection
                con.requestMethod = method
                con.connectTimeout = 15000; con.readTimeout = 60000
                if (sent.isNotEmpty()) con.setRequestProperty("X-Track-Key", sent)
                if (body != null) { con.doOutput = true; con.setRequestProperty("Content-Type", type); con.outputStream.use { it.write(body) } }
                val code = con.responseCode
                Answer(code, (if (code < 400) con.inputStream else con.errorStream)?.use { it.readBytes() } ?: ByteArray(0)).also { con.disconnect() }
            }.getOrNull()
        }
        // The key was removed: sign in again. A late answer about an older key must not undo a newer sign-in.
        if (got?.code == 401 && sent.isNotEmpty() && sent == key) hold(email, "", lost = true)
        return got
    }
    private fun problem(a: Answer?): String = when {
        a == null -> "No connection. Try again when you have signal."
        a.code == 200 -> ""
        else -> runCatching { JSONObject(a.text).str("error") }.getOrDefault("").ifEmpty { "That did not work. Please try again." }
    }

    // Step one: the site emails a six-digit code. Returns what went wrong, or nothing.
    suspend fun sendCode(address: String): String { busy = true; return problem(call("POST", "/api/tracks/signin", JSONObject().put("email", address).toString().toByteArray())).also { busy = false } }

    // Step two: the code turns into a key kept on this phone, so there is no signing in again.
    suspend fun confirm(address: String, code: String): String {
        busy = true
        val a = call("POST", "/api/tracks/signin/confirm", JSONObject().put("email", address).put("code", code).toString().toByteArray())
        busy = false
        problem(a).let { if (it.isNotEmpty()) return it }
        val k = runCatching { JSONObject(a!!.text).str("key") }.getOrDefault("")
        if (k.isEmpty()) return "That did not work. Please try again."
        hold(address.lowercase(), k)
        sync()
        return ""
    }
    suspend fun signOut() { call("POST", "/api/tracks/signout"); hold(email, ""); note = "" }

    // Removes the account and everything in it from the site. Tracks already on this phone stay on this phone.
    suspend fun deleteAccount(): String {
        busy = true
        val wrong = problem(call("DELETE", "/api/tracks/account"))
        busy = false
        if (wrong.isEmpty()) { hold("", ""); Memory.keep("acctGone", emptySet()); Memory.keep("acctPhotos", emptySet()); note = "" }
        return wrong
    }

    // Turns the web link for one saved track on or off. On gives the link; off, or any failure, gives nothing.
    suspend fun share(track: SavedTrack, on: Boolean): String? {
        val a = call("POST", "/api/tracks/${track.key}/share", JSONObject().put("action", if (on) "on" else "off").toString().toByteArray())
        if (a?.code != 200) return null
        return runCatching { JSONObject(a.text).str("token") }.getOrDefault("").ifEmpty { null }?.let { Site.BASE + "/tracks.html?s=" + it }
    }

    // A track deleted on this phone is deleted from the account too.
    fun removed(track: SavedTrack) { if (signedIn) { Memory.keep("acctGone", Memory.list("acctGone") + track.key); sync() } }

    fun sync() { if (signedIn) scope.launch { runSync() } }

    // Makes the phone and the account match: deletions first, then tracks the phone has that the account lacks or has an older
    // copy of, then tracks the account has that the phone lacks. Photos travel with their tracks.
    suspend fun runSync() {
        if (!signedIn || busy) return
        busy = true
        note = "Syncing…"
        try {
            Shelf.load()
            for (id in Memory.list("acctGone")) if (call("DELETE", "/api/tracks/$id")?.code == 200) Memory.keep("acctGone", Memory.list("acctGone") - id)
            val listing = call("GET", "/api/tracks")
            val listed = if (listing?.code == 200) runCatching { JSONArray(listing.text).objects() }.getOrNull() else null
            if (listed == null) { note = if (signedIn) "Could not reach the site. Your tracks are safe on this phone." else "Please sign in again."; return }
            val there = listed.associateBy { it.str("id").lowercase() }
            var sent = 0; var got = 0
            // Tracks deleted on the website or another phone are removed here too.
            call("GET", "/api/tracks/gone")?.takeIf { it.code == 200 }?.let { a ->
                val dead = runCatching { JSONArray(a.text).strings() }.getOrDefault(emptyList()).map { it.lowercase() }.toSet()
                for (t in Shelf.tracks.toList()) if (t.key in dead) Shelf.delete(t)
            }
            for (t in Shelf.tracks.toList()) {
                for (m in t.marks) sendPhoto(m)
                val copy = there[t.key]
                if (copy != null) {
                    // Changed on the website since this phone last changed it: take that copy.
                    if (copy.optDouble("edited", 0.0) > (t.edited ?: 0.0) + 1) {
                        fetch(t.key)?.let { Shelf.save(it); got++ }
                        continue
                    }
                    if (copy.optInt("points") == t.pts.size && copy.str("title") == t.title.orEmpty() && SavedTrack.marks(copy).map { it.copy(id = it.id.lowercase()) } == t.marks.map { it.copy(id = it.id.lowercase()) }) continue
                }
                val body = withContext(Dispatchers.Default) { t.json().toString().toByteArray() }
                if (call("PUT", "/api/tracks/${t.key}", body)?.code == 200) sent++
            }
            val here = Shelf.tracks.map { it.key }.toSet() + Memory.list("acctGone")
            for (id in there.keys) if (id !in here) fetch(id)?.let { t -> for (m in t.marks) getPhoto(m); Shelf.save(t); got++ }
            note = "Synced at " + LocalTime.now().format(DateTimeFormatter.ofPattern("h:mm a", Locale.US)) + if (sent + got > 0) " ($sent sent, $got received)" else ""
        } finally { busy = false }
    }
    private suspend fun fetch(id: String): SavedTrack? = call("GET", "/api/tracks/$id")?.takeIf { it.code == 200 }?.let { a -> withContext(Dispatchers.Default) { runCatching { SavedTrack.read(JSONObject(a.text)) }.getOrNull() } }
    private suspend fun sendPhoto(m: TrackMark) {
        val file = m.photo ?: return
        if (file in Memory.list("acctPhotos")) return
        val data = withContext(Dispatchers.IO) { runCatching { File(Shelf.photos, file).readBytes() }.getOrNull() } ?: return
        if (call("PUT", "/api/tracks/photo/" + file.removeSuffix(".jpg").lowercase(), data, "image/jpeg")?.code == 200) Memory.keep("acctPhotos", Memory.list("acctPhotos") + file)
    }
    private suspend fun getPhoto(m: TrackMark) {
        val file = m.photo?.substringAfterLast('/') ?: return
        val local = File(Shelf.photos, file)
        if (local.exists()) return
        val a = call("GET", "/api/tracks/photo/" + file.removeSuffix(".jpg").lowercase()) ?: return
        if (a.code == 200) { withContext(Dispatchers.IO) { runCatching { local.writeBytes(a.data) } }; Memory.keep("acctPhotos", Memory.list("acctPhotos") + file) }
    }
}

// Signs in with an emailed code, or shows who is signed in. Wherever a form needs an email, this box takes its place.
@Composable
fun AccountBox(why: String, bad: Boolean = false) {
    var address by remember { mutableStateOf(Account.email) }
    var code by remember { mutableStateOf("") }
    var waiting by remember { mutableStateOf(false) }
    var wrong by remember { mutableStateOf("") }
    val scope = rememberCoroutineScope()
    fun useCode() { if (!Account.busy) scope.launch { wrong = Account.confirm(address.trim(), code.trim()); if (Account.signedIn) { waiting = false; code = "" } } }
    Column(Modifier.fillMaxWidth().card(edge = if (bad) alarm else Look.line, width = if (bad) 2.dp else 1.dp).padding(14.dp), Arrangement.spacedBy(10.dp)) {
        when {
            Account.signedIn -> Row(horizontalArrangement = Arrangement.spacedBy(10.dp), verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Filled.AccountCircle, null, tint = Look.primary)
                Column(Modifier.weight(1f)) { Small("Signed in"); Text(Account.email, fontSize = 15.sp, fontWeight = FontWeight.SemiBold, maxLines = 1, overflow = TextOverflow.Ellipsis) }
                WideButton("Sign out", modifier = Modifier, strong = false) { scope.launch { Account.signOut() } }
            }
            waiting -> {
                TypeBox("6-digit code from the email", code, { typed -> code = typed.filter { it.isDigit() }.take(6); if (code.length == 6) useCode() }, keys = KeyboardType.Number)
                Small("We sent it to $address. Check spam if it is not there in a minute.")
                WideButton(if (Account.busy) "Signing in…" else "Sign in", Icons.Filled.Check, enabled = !Account.busy) { if (code.length == 6) useCode() else wrong = "Type the 6 digits from the email." }
                WideButton("Use a different email", strong = false) { waiting = false; wrong = "" }
            }
            else -> {
                if (Account.dropped) Body("This phone was signed out of the site. Sign in again. Nothing on this phone was lost.", weight = FontWeight.SemiBold)
                TypeBox("Your email", address, { address = it }, wrong = bad || wrong.isNotEmpty(), keys = KeyboardType.Email)
                Small("Never shown. $why We email a 6-digit code to sign you in, once, for the whole app. No password.")
                WideButton(if (Account.busy) "Sending…" else "Email me a sign-in code", Icons.Filled.Email, enabled = !Account.busy) {
                    address = address.trim()
                    if (!address.contains("@")) wrong = "Type your email address first."
                    else scope.launch { wrong = Account.sendCode(address); if (wrong.isEmpty()) waiting = true }
                }
            }
        }
        if (wrong.isNotEmpty()) Small(wrong, color = alarm, weight = FontWeight.SemiBold)
    }
}

// Asks before something that cannot be undone.
@Composable
fun Sure(words: String, yes: String, no: String = "Keep it", close: () -> Unit, go: () -> Unit) {
    AlertDialog(close, confirmButton = { WideButton(yes, modifier = Modifier, tint = alarm) { close(); go() } }, dismissButton = { WideButton(no, modifier = Modifier, strong = false, onClick = close) },
        text = { Text(words, fontSize = 16.sp, color = Look.ink) }, containerColor = Look.card)
}

@Composable
fun AccountScreen(close: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var asking by remember { mutableStateOf(false) }
    var wrong by remember { mutableStateOf("") }
    OverScreen("Your account", close) {
        AccountBox("One sign-in covers your tracks, services, gatherings and questions.")
        if (!Account.signedIn) Small("Everything can be read with no account. Sign in to post a gathering or a service, and to keep your tracks safe. Tracks already on this phone are then saved to your account.")
        else {
            WideButton(if (Account.busy) "Syncing…" else "Sync my tracks now", Icons.Filled.Sync, enabled = !Account.busy) { Account.sync() }
            if (Account.note.isNotEmpty()) Small(Account.note)
            WideButton("See your tracks on the website", Icons.Filled.Language, strong = false) { context.openWeb(Site.BASE + "/tracks") }
            WideButton("My ads and services", Icons.Filled.Sell, strong = false) { App.sheet = Sheet.MyAds }
            WideButton("Delete my account", Icons.Filled.Delete, strong = false, tint = alarm) { asking = true }
            Small("Removes the account and its saved tracks and photos from our server. Tracks on this phone stay.")
            if (wrong.isNotEmpty()) Small(wrong, color = alarm)
        }
    }
    if (asking) Sure("Delete your account and everything saved in it? This cannot be undone.", "Delete my account", close = { asking = false }) { scope.launch { wrong = Account.deleteAccount() } }
}
