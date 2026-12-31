package com.brianward.quartzsitecampfire

import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import java.time.format.DateTimeFormatter
import java.time.temporal.ChronoUnit
import java.util.Locale
import kotlin.math.PI
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.roundToInt
import kotlin.math.sin

// Days are Quartzsite days, wherever the phone is.
val townZone: ZoneId = ZoneId.of("America/Phoenix")

// One line of the "On today" card. minutes is the time of day; null means no time is listed, -1 means it runs for days and is on now.
data class TodayItem(val name: String, val place: String, val minutes: Int?) {
    val time: String get() {
        val m = minutes ?: return "Any time"
        if (m < 0) return "On now"
        val hour = m / 60; val rest = m % 60
        return (if (hour % 12 == 0) 12 else hour % 12).toString() + (if (rest > 0) String.format(Locale.US, ":%02d", rest) else "") + (if (hour < 12) " am" else " pm")
    }
}

// Works out what is on for a day, the same way the website's front page does.
object DayBook {
    private val START = Regex("^(\\d{1,2})(?::(\\d\\d))? ?([ap])m (.+)$")
    private val CLOCK = Regex("\\b(\\d{1,2})(?::(\\d\\d))? ?([ap])m\\b", RegexOption.IGNORE_CASE)
    private val NOON = Regex("\\bnoon\\b", RegexOption.IGNORE_CASE)
    private val SPLIT = Regex(", (?=\\d{1,2}(?::\\d\\d)? ?[ap]m )")
    private val STREET = Regex(",? ?\\d{2,5}[A-Z]? [NSEW]?\\.? ?[A-Z].*$")

    private fun minutes(p: List<String>) = ((p[1].toIntOrNull() ?: 0) % 12 + (if (p[3].lowercase() == "p") 12 else 0)) * 60 + (p[2].toIntOrNull() ?: 0)
    private fun day(key: String): Long = runCatching { LocalDate.parse(key).toEpochDay() }.getOrDefault(0)

    fun today(): LocalDate = LocalDate.now(townZone)
    fun key(offset: Int): String = today().plusDays(offset.toLong()).toString()
    private fun nowMinutes() = ZonedDateTime.now(townZone).let { it.hour * 60 + it.minute }

    fun heading(offset: Int): String {
        if (offset == 0) return "On today"
        return (if (offset == 1) "Tomorrow, " else "Coming up, ") + today().plusDays(offset.toLong()).format(DateTimeFormatter.ofPattern("EEEE, MMM d", Locale.US))
    }

    // "Rice Ranch RV Park, 400 N Moon Mountain Ave" becomes "Rice Ranch RV Park".
    private fun short(place: String) = STREET.replace(place, "").ifEmpty { place }

    fun list(k: String, isToday: Boolean, shows: List<Show>, news: List<CalendarItem>): List<TodayItem> {
        val rows = ArrayList<TodayItem>()
        val seen = HashSet<String>()
        fun add(name: String, place: String, at: Int?) { if (seen.add(name.lowercase())) rows.add(TodayItem(name, place, at)) }
        for (show in shows) {
            if (!show.sure || show.start.length != 10) continue
            val end = show.end.ifEmpty { show.start }
            if (k < show.start || k > end) continue
            val length = day(end) - day(show.start) + 1
            if (length > 4 && k != show.start && k != end) continue
            for (piece in SPLIT.split(show.name)) {     // "2pm Back Again, 6pm Band-Aid the Band" is two things
                val p = START.find(piece)?.groupValues
                if (p != null) { add(p[4], short(show.place), minutes(p)); continue }
                var at: Int? = null
                if (length <= 4) at = CLOCK.find(show.whenText)?.let { minutes(it.groupValues) } ?: if (NOON.containsMatchIn(show.whenText)) 720 else null
                add(piece, short(show.place), at)
            }
        }
        for (item in news) if (k >= item.start && k <= item.end && (day(item.end) - day(item.start) < 4 || k == item.start)) add(item.title, item.place, null)
        rows.sortBy { it.minutes ?: 9999 }
        if (isToday) for (show in shows) {
            if (!show.sure || show.start.length != 10 || show.end.isEmpty()) continue
            if (k > show.start && k < show.end && day(show.end) - day(show.start) >= 4) add(show.name, short(show.place), -1)
        }
        return rows
    }

    // The first day, from today on, that still has something on.
    fun next(shows: List<Show>, news: List<CalendarItem>): Pair<Int, List<TodayItem>>? {
        val now = nowMinutes()
        for (offset in 0 until 21) {
            var items = list(key(offset), offset == 0, shows, news)
            if (offset == 0) items = items.filter { val m = it.minutes; m == null || m < 0 || m > now - 120 }
            if (items.isNotEmpty()) return offset to items
        }
        return null
    }
}

// Sunset, the end of twilight and the moon, from the usual almanac formulas: good to a minute or two.
object DesertSky {
    fun dusk(on: LocalDate, lat: Double = Town.LAT, lon: Double = Town.LON): Pair<Instant, Instant> {
        val rad = PI / 180
        val epoch = LocalDate.of(2000, 1, 1)
        val n = ChronoUnit.DAYS.between(epoch, on).toDouble()
        val j = n - lon / 360 + 0.0009
        val m = (357.5291 + 0.98560028 * j) % 360
        val c = 1.9148 * sin(m * rad) + 0.02 * sin(2 * m * rad)
        val l = (m + c + 282.9372) % 360
        val noon = j + 0.0053 * sin(m * rad) - 0.0069 * sin(2 * l * rad)
        val dec = asin(sin(l * rad) * sin(23.44 * rad))
        fun sinks(altitude: Double): Instant {
            val h = acos((sin(altitude * rad) - sin(lat * rad) * sin(dec)) / (cos(lat * rad) * cos(dec))) / rad
            return Instant.ofEpochSecond(epoch.toEpochDay() * 86400 + (43200 + (noon + h / 360) * 86400).toLong())
        }
        return sinks(-0.833) to sinks(-6.0)
    }

    // How much of the moon is lit, 0 to 100, and whether it is growing.
    fun moon(now: Instant = Instant.now()): Pair<Int, Boolean> {
        val age = ((now.epochSecond - 947_182_440.0) / 86400) % 29.530589      // from the new moon of January 6, 2000
        return ((1 - cos(age / 29.530589 * 2 * PI)) * 50).roundToInt() to (age < 14.765)
    }

    fun clock(at: Instant): String = at.atZone(townZone).format(DateTimeFormatter.ofPattern("h:mm a", Locale.US))
    fun month(on: LocalDate): String = on.format(DateTimeFormatter.ofPattern("MMM", Locale.US))
}
