package com.brianward.blythelocal

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class SiteError(message: String) : Exception(message)

// One comment or reply in a thread. A reply to a comment sits one step under it, as on the website.
data class Reply(val id: String, val name: String, val text: String, val depth: Int = 0, val ts: Double = 0.0, val up: Int = 0, val waiting: Boolean = false)

// What people said about a news article.
data class Talk(val qid: String, val up: Int, val replies: List<Reply>)

// A news story or a neighbor's post, as the site sends it.
data class Story(
    val id: String, val title: String, val body: String, val image: String, val link: String, val ts: Double,
    val neighbor: String = "", val town: String = "", val replies: List<Reply> = emptyList(), val kind: String = "",
    val up: Int = 0, val talk: String = "", val waiting: Boolean = false,
    // Posted by someone signed in, so a private message can reach them. Mine: this account wrote it. Person: the name opens a profile.
    val canMessage: Boolean = false, val mine: Boolean = false, val person: Boolean = false
) {
    // The address that opens this on the website.
    val shareUrl: String get() = Site.BASE + "/p/" + (if (neighbor.isEmpty()) id else id.drop(1))
}

// A for-sale, wanted, garage sale, rental or service listing.
data class Listing(
    val id: String, val title: String, val price: String, val cat: String, val area: String, val text: String,
    val addr: String, val hours: String, val photos: List<String>, val sold: Boolean, val ts: Double,
    val beds: String, val baths: String, val size: String, val phone: String
) {
    val homeLine: String get() = listOf(if (beds.isEmpty()) "" else "$beds bed", if (baths.isEmpty()) "" else "$baths bath", size).filter { it.isNotEmpty() }.joinToString(" · ")
    // Which part of Market it belongs in. Odd jobs were folded into Service wanted, so older ones show there.
    val kind: String get() = if (cat == "oddjob") "needed" else if (cat in listOf("wanted", "yardsale", "services", "needed", "rent", "rentgear", "space", "handneed", "handoffer")) cat else "sale"
}

data class ChatLine(val mine: Boolean, val text: String, val ts: Double, val photo: String = "", val photoState: String = "")
data class Conversation(val id: String, val topic: String, val with: String, val unread: Int, val closed: Boolean, val ts: Double, val messages: List<ChatLine>, val typing: Boolean = false)
// What a neighbor chose to show about themselves, and their latest posts.
data class PersonPost(val id: String, val text: String, val ts: Double)
data class Person(val name: String, val town: String, val since: String, val work: String, val likes: String, val bio: String, val canMessage: Boolean, val posts: List<PersonPost>)

// Which emails a person asked for, and the words their job alerts watch for.
data class Alerts(val roads: Boolean, val replies: Boolean, val news: Boolean, val jobs: Boolean, val jobWords: String)

// held: the check did not pass it, so others do not see it, and why says the reason. waiting: the check has not run yet.
data class OwnListing(val id: String, val title: String, val sold: Boolean, val token: String, val held: Boolean = false, val waiting: Boolean = false, val why: String = "")

fun JSONObject.str(key: String): String = if (isNull(key)) "" else optString(key, "")
fun JSONObject.num(key: String): Double = if (isNull(key)) 0.0 else optDouble(key, 0.0).let { if (it.isNaN()) 0.0 else it }
fun JSONArray?.strings(): List<String> { val out = ArrayList<String>(); if (this != null) for (i in 0 until length()) { val s = optString(i, ""); if (s.isNotEmpty() && !isNull(i)) out.add(s) }; return out }
fun JSONArray?.objects(): List<JSONObject> { val out = ArrayList<JSONObject>(); if (this != null) for (i in 0 until length()) optJSONObject(i)?.let { out.add(it) }; return out }

// Everything the app asks the website for.
object Site {
    val HOST: String = BuildConfig.HOST
    val BASE: String = "https://" + HOST
    var cacheDir: File? = null
    // True when the last load had to fall back on the copy saved on the phone.
    var usedSavedCopy = false

    fun photo(id: String) = "$BASE/_blob/$id"
    fun link(id: String) = "$BASE/l/$id"

    private fun zone(): TimeZone = TimeZone.getTimeZone("America/Los_Angeles")

    // The date something was posted, then how long ago: "Dec 19 · 2 hr. ago". The year shows when it is not this year.
    fun stamp(ts: Double): String {
        val whenMs = ts.toLong()
        val a = Calendar.getInstance(zone()).apply { timeInMillis = whenMs }
        val b = Calendar.getInstance(zone())
        val f = SimpleDateFormat(if (a.get(Calendar.YEAR) == b.get(Calendar.YEAR)) "MMM d" else "MMM d, yyyy", Locale.US)
        f.timeZone = zone()
        val ago = android.text.format.DateUtils.getRelativeTimeSpanString(whenMs, System.currentTimeMillis(), android.text.format.DateUtils.MINUTE_IN_MILLIS, android.text.format.DateUtils.FORMAT_ABBREV_RELATIVE)
        return f.format(Date(whenMs)) + " · " + ago
    }

    private fun open(path: String, body: String? = null): Pair<Int, String> {
        val c = URL(BASE + path).openConnection() as HttpURLConnection
        c.connectTimeout = 20000
        c.readTimeout = 20000
        try {
            if (body != null) {
                c.requestMethod = "POST"
                c.doOutput = true
                c.setRequestProperty("Content-Type", "application/json")
                c.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
            }
            val code = c.responseCode
            val stream = if (code in 200..299) c.inputStream else c.errorStream
            val text = stream?.bufferedReader(Charsets.UTF_8)?.use { it.readText() } ?: ""
            return Pair(code, text)
        } finally {
            c.disconnect()
        }
    }

    // Reads from the website and keeps a copy. With no signal, the last copy is used, so the app still opens with something to read.
    suspend fun get(path: String): String = withContext(Dispatchers.IO) {
        val saved = cacheDir?.let { File(it, "site" + path.replace("/", "_").replace("?", "_")) }
        try {
            val (code, text) = open(path)
            if (code !in 200..299) throw SiteError("The site did not answer.")
            try { saved?.writeText(text) } catch (e: Exception) { }
            text
        } catch (e: Exception) {
            if (saved != null && saved.exists()) { usedSavedCopy = true; saved.readText() } else throw e
        }
    }

    private suspend fun rows(path: String): List<JSONObject> = JSONArray(get(path)).objects()

    // Sends JSON and reads the answer. The site's own words are used when it says no.
    suspend fun post(path: String, body: JSONObject): JSONObject = withContext(Dispatchers.IO) {
        val (code, text) = try { open(path, body.toString()) } catch (e: Exception) { throw SiteError("Could not reach Blythe Local. Check your signal and try again.") }
        val answer = try { JSONObject(text) } catch (e: Exception) { JSONObject() }
        if (code !in 200..299) throw SiteError(answer.str("error").ifEmpty { answer.str("message") }.ifEmpty { "That did not work. Please try again." })
        answer
    }

    // The same, for answers that are a list.
    private suspend fun postRows(path: String, body: JSONObject): List<JSONObject> = withContext(Dispatchers.IO) {
        val (code, text) = open(path, body.toString())
        if (code !in 200..299) throw SiteError("That did not work. Please try again.")
        JSONArray(text).objects()
    }

    suspend fun news(): List<Story> {
        val out = ArrayList<Story>()
        for (row in rows("/api/docs/posts")) {
            val id = row.str("id")
            val d = row.optJSONObject("data") ?: continue
            if (id.isEmpty() || d.str("board") != "alerts" || d.str("parent").isNotEmpty()) continue
            // Weather alerts are left out here, as in the iPhone app.
            if (id.startsWith("wx") && id.length == 32) continue
            val whole = d.str("text").replace("(Automated update.)", "").trim()
            if (whole.isEmpty()) continue
            var title = whole
            var body = ""
            val cut = whole.indexOf('\n')
            if (cut in 0..140) {
                title = whole.substring(0, cut)
                body = whole.substring(cut + 1).trim()
            } else if (whole.length > 90) {
                title = whole.take(90) + "…"
                body = whole
            }
            val image = d.str("img")
            out.add(Story(id, title, body, if (image.startsWith("https://")) image else "", d.str("url"), d.num("ts")))
        }
        return out.sortedByDescending { it.ts }
    }

    // What neighbors posted, once it has been checked, and the comment threads on news articles.
    suspend fun neighborPosts(key: String): Pair<List<Story>, Map<String, Talk>> {
        val out = ArrayList<Story>()
        val talk = HashMap<String, Talk>()
        // Signed in, the list leaves out people this account blocked.
        val list = if (key.isEmpty()) rows("/api/questions") else try {
            postRows("/api/questions/list", JSONObject().put("keys", JSONArray()).put("mkey", key))
        } catch (e: Exception) { rows("/api/questions") }
        for (row in list) {
            val id = row.str("id")
            val d = row.optJSONObject("data") ?: continue
            if (id.isEmpty() || d.str("kind") == "history") continue
            // Replies in reading order: each comment is followed by the replies written under it, each one step further in.
            val answers = d.optJSONArray("answers").objects()
            val known = answers.map { it.str("id") }.toSet()
            val replies = ArrayList<Reply>()
            val seen = HashSet<String>()
            fun add(a: JSONObject, depth: Int) {
                val aid = a.str("id")
                if (aid.isEmpty() || !seen.add(aid)) return
                if (a.str("text").isNotEmpty()) replies.add(Reply(aid, a.str("name").ifEmpty { "A neighbor" }, a.str("text"), depth, a.num("ts"), a.num("up").toInt()))
                for (c in answers) if (c.str("parent") == aid) add(c, depth + 1)
            }
            for (a in answers) if (a.str("parent").isEmpty() || !known.contains(a.str("parent"))) add(a, 0)
            if (d.str("kind") == "article") {
                if (d.str("post").isNotEmpty()) talk[d.str("post")] = Talk(id, d.num("up").toInt(), replies)
                continue
            }
            val whole = d.str("text").trim()
            if (whole.isEmpty()) continue
            val firstLine = whole.lineSequence().firstOrNull { it.isNotBlank() } ?: whole
            val title = if (firstLine.length > 90) firstLine.take(90) + "…" else firstLine
            val photo = d.optJSONArray("photos").strings().firstOrNull()?.let { photo(it) } ?: ""
            out.add(Story("q$id", title, if (whole == title) "" else whole, photo, "", d.num("ts"),
                neighbor = d.str("name").ifEmpty { "A neighbor" }, town = d.str("town"), replies = replies, kind = d.str("kind"), up = d.num("up").toInt(), waiting = d.optBoolean("waiting", false),
                canMessage = d.optBoolean("msg", false), mine = d.optBoolean("mine", false), person = d.optBoolean("who", false)))
        }
        return Pair(out, talk)
    }

    suspend fun listings(): List<Listing> {
        val out = ArrayList<Listing>()
        for (row in rows("/api/docs/listings")) {
            val id = row.str("id")
            val d = row.optJSONObject("data") ?: continue
            val title = d.str("title")
            if (id.isEmpty() || title.isEmpty()) continue
            out.add(Listing(id, title, d.str("price"), d.str("cat"), d.str("area"), d.str("text"), d.str("addr"), d.str("hours"),
                d.optJSONArray("photos").strings(), d.optBoolean("sold", false), d.num("ts"), d.str("beds"), d.str("baths"), d.str("size"), d.str("phone")))
        }
        return out.sortedByDescending { it.ts }
    }

    // The comment thread for a news article, made the first time someone uses it.
    suspend fun articleThread(articleId: String): String =
        post("/api/articles/$articleId/talk", JSONObject()).str("qid").ifEmpty { throw SiteError("That did not work. Please try again.") }

    // A neighbor's own news, question or request for help. It shows to everyone once it has been checked.
    suspend fun postNews(text: String, town: String, name: String, key: String) {
        post("/api/questions", JSONObject().put("text", text).put("town", town).put("name", name).put("kind", "news").put("photos", JSONArray()).put("mkey", key))
    }

    // Mark a post helpful. Returns how many have.
    suspend fun thanks(id: String, key: String): Int =
        post("/api/questions/$id/thanks", JSONObject().put("aid", "").put("off", false).put("mkey", key)).num("up").toInt()

    // Comment on a post. It shows to others once it has been checked.
    suspend fun reply(id: String, text: String, name: String, key: String) {
        val body = JSONObject().put("text", text).put("name", name)
        if (key.isNotEmpty()) body.put("mkey", key)
        post("/api/questions/$id/answer", body)
    }

    // The name other people see on what you send.
    suspend fun alias(key: String, set: String = ""): String {
        val body = JSONObject().put("key", key)
        if (set.isNotEmpty()) body.put("alias", set)
        return post("/api/me/alias", body).str("alias")
    }

    // ----- Private messages -----
    private fun conversations(rows: List<JSONObject>): List<Conversation> = rows.mapNotNull { t ->
        val id = t.str("id"); if (id.isEmpty()) return@mapNotNull null
        val lines = t.optJSONArray("msgs").objects().map { m -> ChatLine(m.optBoolean("mine", false), m.str("text"), m.num("ts"), m.str("photo"), m.str("photoState")) }
        Conversation(id, t.str("topic"), t.str("with"), t.num("unread").toInt(), t.optBoolean("closed", false), t.num("ts"), lines, t.optBoolean("typing", false))
    }

    suspend fun inbox(key: String): List<Conversation> = conversations(postRows("/api/pm/list", JSONObject().put("key", key).put("v2", true)))

    // The chat on screen, asked for every few seconds. It marks what is there as read.
    suspend fun openChat(key: String, thread: String): Conversation? =
        conversations(postRows("/api/pm/open", JSONObject().put("key", key).put("threads", JSONArray().put(thread)).put("typing", false).put("all", true))).firstOrNull()

    // Sends a message. A first message names what it is about (a listing, a post, an event or a person); later ones name the conversation.
    suspend fun send(key: String, text: String, name: String, thread: String = "", listing: String = "", post: String = "", event: String = "", to: String = "", photo: String = ""): String {
        val body = JSONObject().put("key", key).put("text", text).put("name", name)
        if (photo.isNotEmpty()) body.put("photo", photo)
        if (to.isNotEmpty()) body.put("to", to)
        if (listing.isNotEmpty()) body.put("listing", listing)
        if (post.isNotEmpty()) body.put("post", post)
        if (event.isNotEmpty()) body.put("event", event)
        if (thread.isNotEmpty()) body.put("thread", thread)
        return post("/api/pm/send", body).str("thread")
    }

    // A neighbor's profile, by the name they post under.
    suspend fun person(name: String): Person {
        val p = JSONObject(get("/api/person?name=" + java.net.URLEncoder.encode(name, "UTF-8")))
        return Person(p.str("name").ifEmpty { name }, p.str("town"), p.str("since"), p.str("work"), p.str("likes"), p.str("bio"), p.optBoolean("msg", false),
            p.optJSONArray("posts").objects().map { PersonPost(it.str("id"), it.str("text"), it.num("ts")) })
    }

    // action is read, block or report.
    suspend fun mark(key: String, thread: String, action: String) { post("/api/pm/mark", JSONObject().put("key", key).put("thread", thread).put("action", action)) }

    // ----- Photos, listings and events -----
    suspend fun uploadPhoto(jpeg: ByteArray): String = withContext(Dispatchers.IO) {
        val c = URL(BASE + "/api/photos").openConnection() as HttpURLConnection
        c.connectTimeout = 20000; c.readTimeout = 60000
        try {
            c.requestMethod = "POST"; c.doOutput = true
            c.setRequestProperty("Content-Type", "image/jpeg")
            c.outputStream.use { it.write(jpeg) }
            val code = c.responseCode
            val text = (if (code in 200..299) c.inputStream else c.errorStream)?.bufferedReader(Charsets.UTF_8)?.use { it.readText() } ?: ""
            val answer = try { JSONObject(text) } catch (e: Exception) { JSONObject() }
            val id = answer.str("id")
            if (code !in 200..299 || id.isEmpty()) throw SiteError(answer.str("error").ifEmpty { "A photo could not be sent. Try again, or post without it." })
            id
        } finally { c.disconnect() }
    }

    // Posts a listing for someone who is signed in.
    suspend fun postListing(key: String, fields: JSONObject) {
        val answer = post("/api/ads", fields.put("key", key))
        if (!answer.optBoolean("published", false)) throw SiteError("Your sign-in ran out. Sign in again and post once more.")
    }

    suspend fun myListings(key: String): List<OwnListing> {
        val rows = postRows("/api/ads/mine", JSONObject().put("key", key)).mapNotNull { d ->
            val id = d.str("id"); if (id.isEmpty()) null else OwnListing(id, d.str("title"), d.optBoolean("sold", false), d.str("token"), d.optBoolean("flag", false), d.optBoolean("waiting", false))
        }
        if (rows.none { it.held }) return rows
        // Why a listing was held comes with the account's alerts.
        val why: Map<String, String> = try {
            post("/api/me/bell", JSONObject().put("key", key).put("held", true)).optJSONArray("mine").objects().filter { it.str("kind") == "held" }.associate { it.str("lid") to it.str("why") }
        } catch (e: Exception) { emptyMap() }
        return rows.map { if (it.held) it.copy(why = why[it.id] ?: "") else it }
    }

    // action is sold, unsold or delete.
    suspend fun manage(item: OwnListing, action: String) { post("/api/ads/" + item.id + "/manage", JSONObject().put("token", item.token).put("action", action)) }

    suspend fun addEvent(fields: JSONObject) { post("/api/meetups", fields) }

    suspend fun postFeed(text: String, town: String, name: String, key: String, photos: List<String>) {
        post("/api/questions", JSONObject().put("text", text).put("town", town).put("name", name).put("kind", "news").put("photos", JSONArray(photos)).put("mkey", key))
    }

    // A person's email choices. Sending "set" changes them; the answer is always how they stand now.
    suspend fun alerts(key: String, set: JSONObject? = null): Alerts {
        val body = JSONObject().put("key", key)
        if (set != null) body.put("set", set)
        val a = post("/api/me/alerts", body)
        return Alerts(a.optBoolean("roads", false), a.optBoolean("replies", true), a.optBoolean("news", false), a.optBoolean("jobs", false), a.str("jobWords"))
    }

    suspend fun deleteAccount(key: String) { post("/api/me/delete", JSONObject().put("key", key).put("confirm", "delete")) }

    fun today(): String { val f = SimpleDateFormat("yyyy-MM-dd", Locale.US); f.timeZone = zone(); return f.format(Date()) }
    fun dayPlus(days: Int): String { val f = SimpleDateFormat("yyyy-MM-dd", Locale.US); f.timeZone = zone(); return f.format(Date(System.currentTimeMillis() + days * 86400000L)) }

    suspend fun sendCode(email: String) { post("/api/reviews/signin", JSONObject().put("email", email)) }

    suspend fun useCode(email: String, code: String): String =
        post("/api/reviews/code", JSONObject().put("email", email).put("code", code)).str("key").ifEmpty { throw SiteError("That code did not work. Ask for a new one.") }
}

// Who is signed in on this phone, and the language chosen in the app.
object Account {
    private var prefs: SharedPreferences? = null
    var key by mutableStateOf("")
        private set
    var name by mutableStateOf("")
    var email by mutableStateOf("")
    var lang by mutableStateOf("")

    val signedIn: Boolean get() = key.isNotEmpty()

    fun start(context: Context) {
        val p = context.getSharedPreferences("account", Context.MODE_PRIVATE)
        prefs = p
        key = p.getString("memberKey", "") ?: ""
        name = p.getString("name", "") ?: ""
        email = p.getString("email", "") ?: ""
        lang = p.getString("appLang", "") ?: ""
    }

    fun signIn(newKey: String, mail: String) {
        key = newKey; email = mail
        prefs?.edit()?.putString("memberKey", newKey)?.putString("email", mail)?.apply()
    }

    fun rename(to: String) { name = to; prefs?.edit()?.putString("name", to)?.apply() }

    fun choose(language: String) { lang = language; prefs?.edit()?.putString("appLang", language)?.apply() }

    fun forgetEmail() { email = ""; prefs?.edit()?.remove("email")?.apply() }

    fun signOut() {
        key = ""; name = ""
        prefs?.edit()?.remove("memberKey")?.remove("name")?.apply()
    }
}

// What the app has loaded from the website, shared by every screen.
object Store {
    var news by mutableStateOf(listOf<Story>())
    var listings by mutableStateOf(listOf<Listing>())
    // The ids of this account's own listings, so the app does not offer to message yourself.
    var mine by mutableStateOf(setOf<String>())
    var loading by mutableStateOf(false)
    var failed by mutableStateOf(false)
    var savedCopy by mutableStateOf(false)
    private var loadedAt = 0L
    var unread by mutableStateOf(0)

    // How many messages are waiting, for the dot on the envelope.
    suspend fun checkMail() {
        if (!Account.signedIn) { unread = 0; return }
        try { unread = Site.inbox(Account.key).sumOf { it.unread } } catch (e: Exception) { }
    }

    // Loads everything. It does nothing if the last load was under a minute ago.
    suspend fun load(force: Boolean = false) {
        if (loading) return
        if (!force && System.currentTimeMillis() - loadedAt < 60000) return
        loading = true
        Site.usedSavedCopy = false
        var anyWorked = false
        try {
            var rows = Site.news()
            try {
                val (posts, talk) = Site.neighborPosts(Account.key)
                // Each news article carries what people said about it.
                rows = rows.map { s -> talk[s.id]?.let { s.copy(talk = it.qid, up = it.up, replies = it.replies) } ?: s }
                rows = (rows + posts).sortedByDescending { it.ts }
            } catch (e: Exception) { }
            news = rows
            anyWorked = true
        } catch (e: Exception) { }
        try { listings = Site.listings(); anyWorked = true } catch (e: Exception) { }
        mine = if (Account.signedIn) try { Site.myListings(Account.key).map { it.id }.toSet() } catch (e: Exception) { mine } else emptySet()
        failed = !anyWorked
        savedCopy = Site.usedSavedCopy
        if (anyWorked) loadedAt = System.currentTimeMillis()
        loading = false
    }
}
