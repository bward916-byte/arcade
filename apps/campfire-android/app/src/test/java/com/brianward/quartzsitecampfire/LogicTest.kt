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
