package com.brianward.quartzsitecampfire

import org.json.JSONArray
import org.json.JSONObject

// The guide as the site sends it: lists of cards, the camping areas, show dates, map pins and the front page.
data class Photo(val url: String, val page: String, val credit: String)
data class MenuItem(val name: String, val price: Double?)
data class MenuGroup(val name: String, val items: List<MenuItem>)
data class PlaceMenu(val from: String, val day: String, val url: String, val button: String, val groups: List<MenuGroup>) {
    private val prices get() = groups.flatMap { it.items }.mapNotNull { it.price }
    val priced get() = prices.isNotEmpty()
    // "$9 to $21", for the line under the name.
    val range get() = if (prices.isEmpty()) "" else money(prices.min()) + " to " + money(prices.max())
    // Every dish, so a search for "calamari" finds the place.
    val words get() = (listOf("menu") + groups.flatMap { g -> listOf(g.name) + g.items.map { it.name } }).joinToString(" ")

    companion object {
        fun money(v: Double) = if (v == Math.rint(v)) "$" + v.toInt() else String.format(java.util.Locale.US, "$%.2f", v)
    }
}

data class Card(val title: String, val text: String, val map: String, val photo: Photo?, val menu: PlaceMenu?)
data class CardList(val id: String, val section: String, val label: String, val note: String, val cards: List<Card>)
data class Area(val id: String, val name: String, val kind: String, val text: String, val photo: Photo?)
data class Show(val badge: List<String>, val name: String, val whenText: String, val place: String, val sure: Boolean, val details: String, val start: String, val end: String)
data class Pin(val name: String, val lat: Double, val lon: Double, val kind: String, val area: String, val text: String, val list: String, val icon: String)
data class Weather(val months: List<String>, val hi: List<Double>, val lo: List<Double>, val lines: List<List<String>>, val note: String) {
    val searchText get() = "weather temperature cold hot heat wind rain frost climate month winter summer " + lines.joinToString(" ") { it.joinToString(" ") }
}
data class LatePlace(val tag: String, val kind: String, val name: String, val text: String, val map: String, val tel: String, val find: List<String>)
data class LateStep(val head: String, val text: String)
data class Late(val title: String, val lead: String, val spots: List<LatePlace>, val open: List<LatePlace>, val tonight: List<LateStep>, val morning: List<LateStep>)
data class PageFilter(val name: String, val match: String, val any: Boolean) {
    private val pattern by lazy { runCatching { if (any) Regex(match, RegexOption.IGNORE_CASE) else Regex(match) }.getOrNull() }
    fun fits(words: String) = pattern?.containsMatchIn(words) == true
}
data class GuidePage(val id: String, val title: String, val icon: String, val sub: String, val noun: String, val lists: List<String>, val extra: List<String>,
                     val web: String, val note: String, val art: Boolean, val filters: List<PageFilter>) {
    fun count(n: Int): String {
        if (noun.isEmpty()) return if (n == 1) "1 listing" else "$n listings"
        return if (n == 1 && noun.endsWith("s")) "1 " + noun.dropLast(1) else "$n $noun"
    }
}
data class GuideGroup(val name: String, val color: String, val items: List<GuidePage>)

data class Guide(val lists: List<CardList>, val areas: List<Area>, val shows: List<Show>, val calendar: List<Show>, val pins: List<Pin>, val syn: List<List<String>>, val stop: List<String>,
                 val weather: Weather?, val late: Late?, val pages: List<GuideGroup>, val spots: Map<String, Pair<Double, Double>>, val tags: Map<String, String>,
                 val confirmed: Map<String, Long>, val lookup: List<String>) {
    // "18 places", or the page's own small line.
    fun line(page: GuidePage): String {
        if (page.sub.isNotEmpty()) return page.sub
        return page.count(lists.filter { it.id in page.lists && it.id !in page.extra }.sumOf { it.cards.size })
    }
    fun group(id: String) = pages.firstOrNull { g -> g.items.any { it.id == id } }
    fun page(id: String) = group(id)?.items?.firstOrNull { it.id == id }
}

// ---- reading JSON without tripping over a missing or null field ----

fun JSONObject.str(key: String): String = if (isNull(key)) "" else optString(key)
fun JSONObject.objects(key: String): List<JSONObject> = optJSONArray(key).objects()
fun JSONObject.strings(key: String): List<String> = optJSONArray(key).strings()
fun JSONArray?.objects(): List<JSONObject> = if (this == null) emptyList() else (0 until length()).mapNotNull { optJSONObject(it) }
fun JSONArray?.strings(): List<String> = if (this == null) emptyList() else (0 until length()).map { optString(it) }
fun JSONArray?.numbers(): List<Double> = if (this == null) emptyList() else (0 until length()).map { optDouble(it) }
fun JSONArray?.arrays(): List<JSONArray> = if (this == null) emptyList() else (0 until length()).mapNotNull { optJSONArray(it) }

object GuideReader {
    private fun photo(o: JSONObject?): Photo? = o?.let { Photo(it.str("url"), it.str("page"), it.str("credit")) }?.takeIf { it.url.isNotEmpty() }
    private fun menu(o: JSONObject?): PlaceMenu? = o?.let { m ->
        PlaceMenu(m.str("from"), m.str("day"), m.str("url"), m.str("button"), m.objects("groups").map { g ->
            MenuGroup(g.str("name"), g.objects("items").map { MenuItem(it.str("name"), if (it.has("price") && !it.isNull("price")) it.optDouble("price") else null) })
        })
    }
    private fun show(o: JSONObject) = Show(o.strings("b"), o.str("n"), o.str("w"), o.str("p"), o.str("s") == "ok", o.str("d"), o.str("st"), o.str("en"))
    private fun late(o: JSONObject): Late {
        fun places(key: String) = o.objects(key).map { LatePlace(it.str("tag"), it.str("kind"), it.str("name"), it.str("text"), it.str("map"), it.str("tel"), it.strings("find")) }
        fun steps(key: String) = o.objects(key).map { LateStep(it.str("head"), it.str("text")) }
        return Late(o.str("title"), o.str("lead"), places("spots"), places("open"), steps("tonight"), steps("morning"))
    }
    private fun page(o: JSONObject) = GuidePage(o.str("id"), o.str("title"), o.str("icon"), o.str("sub"), o.str("noun"), o.strings("lists"), o.strings("extra"), o.str("web"), o.str("note"),
        o.optBoolean("art"), o.objects("filters").map { PageFilter(it.str("name"), it.str("match"), it.optBoolean("any")) })

    fun read(json: String): Guide {
        val o = JSONObject(json)
        val spots = HashMap<String, Pair<Double, Double>>()
        o.optJSONObject("spots")?.let { s -> for (k in s.keys()) s.optJSONArray(k)?.let { if (it.length() == 2) spots[k] = it.optDouble(0) to it.optDouble(1) } }
        val tags = HashMap<String, String>()
        o.optJSONObject("tags")?.let { t -> for (k in t.keys()) tags[k] = t.str(k) }
        val confirmed = HashMap<String, Long>()
        o.optJSONObject("confirmed")?.let { c -> for (k in c.keys()) confirmed[k] = c.optLong(k) }
        return Guide(
            lists = o.objects("lists").map { l ->
                CardList(l.str("id"), l.str("section"), l.str("label"), l.str("note"), l.objects("cards").map { Card(it.str("title"), it.str("text"), it.str("map"), photo(it.optJSONObject("photo")), menu(it.optJSONObject("menu"))) })
            },
            areas = o.objects("areas").map { Area(it.str("id"), it.str("name"), it.str("kind"), it.str("text"), photo(it.optJSONObject("photo"))) },
            shows = o.objects("shows").map { show(it) },
            calendar = o.objects("calendar").map { show(it) },
            pins = o.objects("pins").map { Pin(it.str("name"), it.optDouble("lat"), it.optDouble("lon"), it.str("kind"), it.str("area"), it.str("text"), it.str("list"), it.str("icon")) },
            syn = o.optJSONArray("syn").arrays().map { it.strings() },
            stop = o.strings("stop"),
            weather = o.optJSONObject("weather")?.let { w -> Weather(w.strings("months"), w.optJSONArray("hi").numbers(), w.optJSONArray("lo").numbers(), w.optJSONArray("lines").arrays().map { it.strings() }, w.str("note")) },
            late = o.optJSONObject("late")?.let { late(it) },
            pages = o.objects("pages").map { g -> GuideGroup(g.str("name"), g.str("color"), g.objects("items").map { page(it) }) },
            spots = spots, tags = tags, confirmed = confirmed, lookup = o.strings("lookup"))
    }
}

// The address, phone numbers and websites inside a place's text, so they can be buttons. The same rules as the website.
class PlaceParts(text: String) {
    val phones = PHONE.findAll(text).map { it.value }.distinct().toList()
    val sites = SITE.findAll(text).map { it.value }.distinct().toList()
    var address = ""
        private set
    var rest = text
        private set

    init {
        STREET.find(text)?.let { m ->
            address = IN_STREET.replace(m.groupValues[1], "").trim(',', ' ', '/')
            rest = text.substring(m.range.last + 1).trim()
        }
        // A single phone number is on the Call button, so it does not need to be read out again.
        if (phones.size == 1) {
            for (lead in listOf(". Call ", ". ", ", ")) rest = rest.replace(lead + phones[0] + ".", ".")
            for (lead in listOf("Call " + phones[0] + ".", phones[0] + ".")) if (rest.startsWith(lead)) rest = rest.removePrefix(lead).trim()
        }
    }

    private companion object {
        val PHONE = Regex("\\(\\d{3}\\) \\d{3}-\\d{4}")
        val SITE = Regex("\\b(?:[a-z0-9-]+\\.)+(?:com|org|net|us|gov)(?:/[A-Za-z0-9/._-]*[A-Za-z0-9/])?")
        val STREET = Regex("^(\\d{2,5}[A-Z]? (?:[NSEW] )?[A-Z0-9][^.]{2,90}?)\\.(?: |$)")
        val IN_STREET = Regex(",? ?\\(\\d{3}\\) \\d{3}-\\d{4}(?: ext\\. ?\\d+)?")
    }
}

// Guide search that knows the words campers use for the same thing: "sewer", "black tank" and "honey wagon" all find the dump stations.
class GuideSearch(raw: String, rawSyn: List<List<String>>, stop: List<String>) {
    // One list for each word of the search: the word itself and every word that means the same.
    private val terms: List<Set<String>>

    init {
        val q = plain(raw)
        val syn = rawSyn.map { g -> g.map { plain(it) } }
        val whole = syn.filter { q in it }
        terms = when {
            q.isEmpty() -> emptyList()
            whole.isNotEmpty() -> listOf(setOf(q) + whole.flatten())
            else -> {
                val out = ArrayList<Set<String>>()
                var rest = " $q "
                // Phrases first, such as "side by side" or "black tank".
                for (group in syn) for (term in group) if (term.contains(' ') && rest.contains(" $term ")) {
                    out.add(group.toSet())
                    rest = rest.replace(" $term ", " ")
                }
                for (word in rest.trim().split(' ')) {
                    if (word.length < 2 || word in stop) continue
                    val one = if (word.endsWith("es")) word.dropLast(2) else if (word.endsWith("s")) word.dropLast(1) else word
                    out.add(setOf(word, one) + syn.filter { word in it || one in it }.flatten())
                }
                out
            }
        }
    }

    val isEmpty get() = terms.isEmpty()

    // True when the text has, for every word searched, that word or one that means the same.
    fun matches(text: String): Boolean {
        if (terms.isEmpty()) return false
        val hay = " " + plain(text) + " "
        return terms.all { t ->
            // A price in dollars answers a how-much question.
            ("cost" in t && text.contains("$")) || t.any { hay.contains(" $it ") || hay.contains(" ${it}s ") || hay.contains(" ${it}es ") }
        }
    }

    companion object {
        // Lower case, letters and digits only, one space between words. Apostrophes go, so "Pattie's" is found by "pattie".
        fun plain(text: String): String {
            val out = StringBuilder()
            for (ch in text.lowercase()) {
                if (ch == '\'' || ch == '\u2019') continue
                out.append(if (ch.isLetterOrDigit() || ch == '&') ch else ' ')
            }
            return out.split(' ').filter { it.isNotEmpty() }.joinToString(" ")
        }
    }
}
