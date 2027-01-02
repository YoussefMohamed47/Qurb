package com.youssef.qurb.adhan

import com.youssef.qurb.TestJson
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import java.io.File
import java.security.MessageDigest
import java.time.Instant
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class VirtueTest {
    // Unit tests run in android/app.
    private val file = File("../../assets/hadith/virtue.json")
    private val cairo = ZoneId.of("Africa/Cairo")

    // 2026-12-31 is a Thursday.
    private val thursday = Instant.parse("2026-12-31T10:00:00Z")
    private val friday = Instant.parse("2027-01-01T10:00:00Z")

    private fun text(name: String, vararg prayers: String) =
        VirtueHadith(Hadith(name, "", ""), prayers.toSet())

    private val some = listOf(text("1", "DHUHR"), text("2", "DHUHR"), text("3", "JUMUAH"))

    /** Change the checksum only together with `tool/build_virtue.py`, never after an edit by hand. */
    @Test
    fun `the texts are unchanged`() {
        val sum = MessageDigest.getInstance("SHA-256").digest(file.readBytes())
            .joinToString("") { "%02x".format(it) }
        assertEquals("83cc16074fb73d1da9a1e34aec2eac81596b36ddbeb83ab7578f467effa4d9a7", sum)
    }

    @Test
    fun `every prayer has a text of its own list`() {
        val hadiths = (TestJson.read(file.readText()) as Map<*, *>)["hadiths"] as List<*>
        val prayers = hadiths.flatMap { (it as Map<*, *>)["prayers"] as List<*> }.toSet()
        assertEquals(Prayer.entries.map { it.name }.toSet() + "JUMUAH", prayers)
    }

    @Test
    fun `Dhuhr of a Friday gets a text about Friday`() =
        assertEquals("3", virtueOf(PrayerTime(Prayer.DHUHR, friday), cairo, some)?.text)

    @Test
    fun `Dhuhr of another day does not`() =
        assertTrue(virtueOf(PrayerTime(Prayer.DHUHR, thursday), cairo, some)?.text in setOf("1", "2"))

    @Test
    fun `the text stays when the adhan ends`() {
        val adhan = PrayerTime(Prayer.DHUHR, thursday)
        assertEquals(virtueOf(adhan, cairo, some), virtueOf(adhan, cairo, some))
    }

    @Test
    fun `the next day has another text`() = assertNotEquals(
        virtueOf(PrayerTime(Prayer.DHUHR, thursday), cairo, some),
        virtueOf(PrayerTime(Prayer.DHUHR, thursday.minusSeconds(86_400)), cairo, some),
    )

    @Test
    fun `without texts the notification has none`() =
        assertNull(virtueOf(PrayerTime(Prayer.ISHA, thursday), cairo, some))

    @Test
    fun `a prayer with its adhan off still gets its hadith`() =
        assertEquals(emptySet<Prayer>(), silencedPrayers(setOf(Prayer.ASR), emptySet()))

    @Test
    fun `a prayer with its hadith off still gets its adhan`() =
        assertEquals(emptySet<Prayer>(), silencedPrayers(emptySet(), setOf(Prayer.ASR)))

    @Test
    fun `a prayer with both off gets nothing`() = assertEquals(
        setOf(Prayer.ASR),
        silencedPrayers(setOf(Prayer.ASR, Prayer.ISHA), setOf(Prayer.ASR, Prayer.FAJR)),
    )

    @Test
    fun `the closed notification shows the hadith itself`() =
        assertEquals("text", closedText("voice", Hadith("text", "source", "grade")))

    @Test
    fun `without a hadith the closed notification names the voice`() =
        assertEquals("voice", closedText("voice", null))

    @Test
    fun `the closed notification has the source and the grade`() =
        assertEquals("source، grade", gradingOf(Hadith("text", "source", "grade")))
}
