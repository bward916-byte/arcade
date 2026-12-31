package com.brianward.quartzsitecampfire

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.time.LocalDate

// The parts that need no phone: reading the guide, searching it, the land answers, the calendar and the sky.
class LogicTest {
    private fun asset(name: String) = File("src/main/assets/$name").readText()
    private val guide by lazy { GuideReader.read(asset("guide.json")) }
    private val land by lazy { LandMap.read(asset("bounds.json"), asset("trust-az.json"))!! }

    @Test fun readsTheGuide() {
        assertTrue(guide.lists.size > 30)
        assertTrue(guide.pins.size > 80)
        assertTrue(guide.pages.size > 5)
        assertNotNull(guide.late)
        assertEquals(12, guide.weather!!.months.size)
        assertTrue(guide.line(guide.page("eat")!!).endsWith("places"))
        for (page in guide.pages.flatMap { it.items }) for (id in page.lists) assertTrue("list $id", guide.lists.any { it.id == id })
    }

    @Test fun searchKnowsTheCampersWords() {
        val f = GuideSearch("black tank", guide.syn, guide.stop)
        assertTrue(f.matches("The dump station is open"))
        assertFalse(f.matches("Pizza and wings"))
        assertTrue(GuideSearch("patties", guide.syn, guide.stop).matches("Pattie's Place"))
    }

    @Test fun splitsAnAddress() {
        val p = PlaceParts("175 W Main St, (928) 927-5585. Open daily 10am to 10pm. sillyalspizza.com")
        assertEquals("175 W Main St", p.address)
        assertEquals(listOf("(928) 927-5585"), p.phones)
        assertEquals(listOf("sillyalspizza.com"), p.sites)
    }

    @Test fun saysWhoseLandItIs() {
        val hiJolly = guide.pins.first { it.area == "hijolly" }
        val laPosa = guide.pins.first { it.area == "lpsouth" }
        assertEquals(true, land.answer(hiJolly.lat, hiJolly.lon, 5.0).onBlm)
        assertTrue(land.answer(laPosa.lat, laPosa.lon, 5.0).words.contains("permit"))
        assertEquals(false, land.answer(33.6655, -114.2168, 5.0).onBlm)
        assertTrue(land.beyond(35.25, -114.9))
        assertTrue(land.geoJson().length > 100_000)
    }

    @Test fun findsWhatIsOn() {
        val s = Show(emptyList(), "2pm Back Again, 6pm Band-Aid the Band", "Sat", "Rice Ranch RV Park, 400 N Moon Mountain Ave", true, "", "2027-01-02", "2027-01-02")
        val on = DayBook.list("2027-01-02", false, listOf(s), emptyList())
        assertEquals(listOf("2 pm", "6 pm"), on.map { it.time })
        assertEquals("Rice Ranch RV Park", on[0].place)
    }

    @Test fun knowsTheSunset() {
        val at = DesertSky.dusk(LocalDate.of(2026, 12, 30)).first.atZone(townZone)
        assertTrue("sunset at $at", at.hour == 17 && at.minute in 38..52)
    }
}

class TrackTest {
    private fun ride(speed: Double) = (0 until 60).map { i -> doubleArrayOf(33.66 + i * 0.0002, -114.22, 300.0 + i, 1_798_000_000.0 + i * 22.24 / speed) }

    @Test fun keepsTheIphoneFormat() {
        val t = SavedTrack("a1b2c3d4-0000-4000-8000-000000000001", 819_000_000.5, 1312.0, 100.0, ride(5.0), listOf(TrackMark("m-1", 33.66, -114.22, "Gate", 1_798_000_001.0, "X.jpg")), 12.0, 60.0, "Dome Rock", 819_000_100.0, listOf(30))
        val o = org.json.JSONObject(t.json().toString())
        assertEquals("A1B2C3D4-0000-4000-8000-000000000001", o.getString("id"))
        val back = SavedTrack.read(o)
        assertEquals(t.pts.size, back.pts.size)
        assertEquals("Gate", back.marks[0].name)
        assertEquals(listOf(30), back.breaks)
        assertEquals("Dome Rock", back.name)
    }

    @Test fun measuresSpeedAndDistance() {
        assertEquals(111_195.0, gap(33.0, -114.0, 34.0, -114.0), 50.0)
        assertTrue(SavedTrack("x", 0.0, 0.0, 0.0, ride(3.0)).speedBands.all { it == 0 })       // about 7 mph
        assertTrue(SavedTrack("x", 0.0, 0.0, 0.0, ride(12.0)).speedBands.drop(3).all { it == 2 })      // about 27 mph
        val run = ReplayTrack(SavedTrack("x", 0.0, 0.0, 0.0, ride(12.0)))
        assertEquals(run.miles / 2, run.spot(0.5).miles, 0.001)
        assertTrue(run.timed && run.hilly)
    }

    @Test fun writesGpxWithAPause() {
        val text = Gpx.write(listOf(SavedTrack("x", 0.0, 0.0, 0.0, ride(5.0), title = "A & B", breaks = listOf(30))))
        assertEquals(2, Regex("<trkseg>").findAll(text).count())
        assertTrue(text.contains("A &amp; B"))
    }
}
