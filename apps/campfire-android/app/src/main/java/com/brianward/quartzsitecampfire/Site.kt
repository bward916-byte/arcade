package com.brianward.quartzsitecampfire

import android.content.Context
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL

data class AlertPost(val id: String, val text: String, val photo: String, val link: String, val ts: Long)
data class Cam(val url: String, val label: String) {
    // The same picture address with a time on the end, so a refresh fetches a new picture.
    fun fresh(at: Long) = url + (if (url.contains("?")) "&" else "?") + "t=" + at / 120_000
}

// One thing on the calendar.
data class CalendarItem(val title: String, val whenText: String, val place: String, val start: String, val end: String, val fromAlerts: Boolean)
data class ShowDates(val start: String, val end: String, val whenText: String, val sure: Boolean)
data class ShowFeed(val dates: Map<String, ShowDates> = emptyMap(), val extra: List<CalendarItem> = emptyList())

class SiteError(message: String, val code: Int = 0) : Exception(message)

// Everything the app asks the website for.
object Site {
    const val BASE = "https://qcampfire.com"
    fun photo(id: String) = "$BASE/_blob/$id"

    fun ago(ts: Long, now: Long = System.currentTimeMillis()): String {
        val minutes = ((now - ts) / 60000).coerceAtLeast(0)
        fun some(n: Long, word: String) = if (n == 1L) "1 $word ago" else "$n ${word}s ago"
        return when {
            minutes < 1 -> "just now"
            minutes < 60 -> some(minutes, "minute")
            minutes < 1440 -> some(minutes / 60, "hour")
            minutes < 10080 -> some(minutes / 1440, "day")
            else -> some(minutes / 10080, "week")
        }
    }

    suspend fun fetch(address: String, body: String? = null, wait: Int = 20000): String = withContext(Dispatchers.IO) {
        val con = URL(if (address.startsWith("http")) address else BASE + address).openConnection() as HttpURLConnection
        con.connectTimeout = 15000
        con.readTimeout = wait
        con.setRequestProperty("User-Agent", "QuartzsiteCampfire-Android/" + BuildConfig.VERSION_NAME)
        try {
            if (address.startsWith("/api/account") && Account.signedIn) con.setRequestProperty("X-Track-Key", Account.key)
            if (body != null) {
                con.requestMethod = "POST"
                con.doOutput = true
                con.setRequestProperty("Content-Type", "application/json")
                if (address.startsWith("/") && Account.signedIn) con.setRequestProperty("X-Track-Key", Account.key)      // signed in: the site knows the email is yours
                con.outputStream.use { it.write(body.toByteArray()) }
            }
            if (con.responseCode >= 400) {
                val said = con.errorStream?.bufferedReader()?.use { it.readText() } ?: ""
                throw SiteError(runCatching { JSONObject(said).str("error") }.getOrDefault("").ifEmpty { "That did not go through. Check your signal and try again." }, con.responseCode)
            }
            con.inputStream.bufferedReader().use { it.readText() }
        } finally {
            con.disconnect()
        }
    }

    suspend fun post(address: String, vararg fields: Pair<String, Any?>): JSONObject = JSONObject(fetch(address, JSONObject(fields.toMap()).toString()).ifBlank { "{}" })

    // Sends a picture or a short video. The site checks it before it shows, and hands back its id.
    suspend fun upload(data: ByteArray, video: Boolean = false): String = withContext(Dispatchers.IO) {
        val con = URL(BASE + if (video) "/api/videos" else "/api/photos").openConnection() as HttpURLConnection
        con.requestMethod = "POST"; con.doOutput = true; con.connectTimeout = 20000; con.readTimeout = 120000
        con.setRequestProperty("Content-Type", if (video) "video/mp4" else "image/jpeg")
        try {
            con.outputStream.use { it.write(data) }
            val said = (if (con.responseCode < 400) con.inputStream else con.errorStream)?.bufferedReader()?.use { it.readText() }.orEmpty()
            val o = runCatching { JSONObject(said) }.getOrDefault(JSONObject())
            if (con.responseCode >= 400 || o.str("id").isEmpty()) throw SiteError(o.str("error").ifEmpty { if (video) "The video did not upload. Try again." else "The photo did not upload. Try again." }, con.responseCode)
            o.str("id")
        } finally { con.disconnect() }
    }

    // A file from the site, kept on the phone for places with no signal. A copy younger than maxAge is used without asking.
    suspend fun kept(context: Context, name: String, maxAge: Long = 0): String? {
        val file = File(context.filesDir, name)
        val saved = withContext(Dispatchers.IO) { if (file.exists()) runCatching { file.readText() }.getOrNull() else null }
        if (saved != null && maxAge > 0 && System.currentTimeMillis() - file.lastModified() < maxAge) return saved
        val fresh = runCatching { fetch("/$name") }.getOrNull()?.takeIf { it.length > 2 } ?: return saved
        withContext(Dispatchers.IO) { runCatching { file.writeText(fresh) } }
        return fresh
    }

    suspend fun packed(context: Context, name: String): String? = withContext(Dispatchers.IO) {
        runCatching { context.assets.open(name).bufferedReader().use { it.readText() } }.getOrNull()
    }

    // The guide already on the phone: the last one downloaded, or the copy that ships inside the app.
    suspend fun savedGuide(context: Context): Guide? = withContext(Dispatchers.Default) {
        val old = runCatching { GuideReader.read(File(context.filesDir, "guide.json").readText()) }.getOrNull()
        if (old != null && old.pages.isNotEmpty()) old else packed(context, "guide.json")?.let { json -> runCatching { GuideReader.read(json) }.getOrNull() }
    }

    // The newest guide from the site, kept for next time.
    suspend fun freshGuide(context: Context): Guide = withContext(Dispatchers.Default) {
        val json = fetch("/api/guide")
        val guide = GuideReader.read(json)
        if (guide.pages.isEmpty()) throw SiteError("The guide did not load.")
        withContext(Dispatchers.IO) { File(context.filesDir, "guide.json").writeText(json) }
        guide
    }

    private suspend fun alertRows(): List<Pair<String, JSONObject>> =
        JSONArray(fetch("/api/docs/posts")).objects().mapNotNull { row -> row.optJSONObject("data")?.let { row.str("id") to it } }
            .filter { (_, d) -> d.str("board") == "alerts" && d.str("parent").isEmpty() }

    // Weather alerts and local news.
    suspend fun alerts(): List<AlertPost> = alertRows()
        .map { (id, d) -> AlertPost(id, d.str("text"), d.str("photo"), d.str("url"), d.optLong("ts")) }
        .filter { it.text.isNotEmpty() || it.photo.isNotEmpty() }.sortedByDescending { it.ts }

    // Alerts that name a day.
    suspend fun datedAlerts(): List<CalendarItem> = runCatching {
        alertRows().mapNotNull { (_, d) ->
            val day = d.str("day")
            val title = d.str("dayTitle").ifEmpty { d.str("text").lineSequence().firstOrNull() ?: "" }
            if (day.length != 10 || title.isEmpty()) null else CalendarItem(title, "", "", day, d.str("dayEnd").takeIf { it.length == 10 && it >= day } ?: day, true)
        }
    }.getOrDefault(emptyList())

    // Dates the service found: fresh dates for the shows in the guide, and other dated events it turned up.
    suspend fun showFeed(): ShowFeed = runCatching {
        val o = JSONObject(fetch("/api/feed/shows"))
        fun end(r: JSONObject, st: String) = r.str("en").takeIf { it.length == 10 && it >= st } ?: st
        ShowFeed(
            o.objects("items").filter { it.str("n").isNotEmpty() && it.str("st").length == 10 }.associate { it.str("n") to ShowDates(it.str("st"), end(it, it.str("st")), it.str("w"), it.optBoolean("ok")) },
            o.objects("extra").filter { it.str("n").isNotEmpty() && it.str("st").length == 10 }.map { CalendarItem(it.str("n"), it.str("w"), it.str("p"), it.str("st"), end(it, it.str("st")), false) })
    }.getOrDefault(ShowFeed())

    // Live traffic cameras near town, from the site's ADOT feed. Empty when there are none.
    suspend fun cams(): List<Cam> = runCatching {
        JSONObject(fetch("/api/feed/cams")).objects("cams").filter { it.str("url").startsWith("http") }.map {
            val road = it.str("road"); val loc = it.str("loc")
            Cam(it.str("url"), ((if (road.isNotEmpty() && !loc.startsWith(road)) "$road · " else "") + loc).ifEmpty { "Traffic camera" })
        }
    }.getOrDefault(emptyList())

    // Sends a correction or a missing listing to the owner. No account needed.
    suspend fun suggest(kind: String, listing: String, details: String) {
        fetch("/api/suggest", JSONObject().put("kind", kind).put("listing", listing).put("details", details).toString())
    }
}
