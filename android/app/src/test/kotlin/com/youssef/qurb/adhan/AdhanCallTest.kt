package com.youssef.qurb.adhan

import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import java.time.Duration
import java.time.Instant
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class AdhanCallTest {
    private val asr = PrayerTime(Prayer.ASR, Instant.parse("2026-12-31T12:46:00Z"))
    private val maghrib = PrayerTime(Prayer.MAGHRIB, Instant.parse("2026-12-31T15:05:00Z"))
    private val times = listOf(asr, maghrib)
    private val never = Instant.EPOCH

    @Test
    fun `an adhan is announced at its time`() {
        assertEquals(asr, adhanToAnnounce(asr.at, times, never))
    }

    @Test
    fun `nothing is announced before the adhan`() {
        assertNull(adhanToAnnounce(asr.at.minusMillis(1), times, never))
    }

    @Test
    fun `an adhan is announced at 4 minutes 59 seconds late`() {
        assertEquals(asr, adhanToAnnounce(asr.at.plusSeconds(299), times, never))
    }

    @Test
    fun `an adhan is not announced at 5 minutes late`() {
        assertNull(adhanToAnnounce(asr.at.plusSeconds(300), times, never))
    }

    @Test
    fun `an adhan is not announced twice`() {
        assertNull(adhanToAnnounce(asr.at.plusSeconds(60), times, asr.at))
    }

    @Test
    fun `the next adhan is announced after the last one`() {
        assertEquals(maghrib, adhanToAnnounce(maghrib.at, times, asr.at))
    }

    @Test
    fun `a prayer that is switched off is not announced`() {
        assertNull(adhanToAnnounce(asr.at, times, never, off = setOf(Prayer.ASR)))
    }

    @Test
    fun `the other prayers are still announced`() {
        assertEquals(maghrib, adhanToAnnounce(maghrib.at, times, never, off = setOf(Prayer.ASR)))
    }

    @Test
    fun `an adhan that a new place moved is not announced again`() {
        val moved = asr.copy(at = asr.at + Duration.ofMinutes(3))
        assertNull(adhanToAnnounce(moved.at, listOf(moved, maghrib), asr.at))
    }

    @Test
    fun `an adhan is announced after the clock was set back by days`() {
        assertEquals(asr, adhanToAnnounce(asr.at, times, asr.at + Duration.ofDays(3)))
    }
}
