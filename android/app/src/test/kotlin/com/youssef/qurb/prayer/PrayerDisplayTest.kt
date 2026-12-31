package com.youssef.qurb.prayer

import java.time.Instant
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Test

class PrayerDisplayTest {
    private val adhan = Instant.parse("2026-12-31T12:00:00Z")
    private val asr = PrayerTime(Prayer.ASR, adhan)
    private val maghrib = PrayerTime(Prayer.MAGHRIB, Instant.parse("2026-12-31T15:00:00Z"))
    private val times = listOf(asr, maghrib)

    @Test
    fun `the next prayer is on screen during the countdown`() =
        assertEquals(asr, stateAt(adhan.minusSeconds(1), times).shown)

    @Test
    fun `the prayer of the adhan is on screen for its ten minutes`() =
        assertEquals(asr, stateAt(adhan, times).shown)

    @Test
    fun `small names have no tashkeel`() =
        assertEquals(
            listOf("الفجر", "الظهر", "العصر", "المغرب", "العشاء"),
            Prayer.entries.map { plain(it.arabicName) },
        )

    @Test
    fun `the short clock uses the given time zone and twelve hours`() =
        assertEquals("٢:٠٠", shortClock(adhan, ZoneId.of("Africa/Cairo")))

    @Test
    fun `the clock marks the afternoon`() =
        assertEquals("٢:٠٠ م", clock(adhan, ZoneId.of("Africa/Cairo")))
}
