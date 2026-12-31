package com.youssef.qurb.prayer

import java.time.Duration
import java.time.Instant
import org.junit.Assert.assertEquals
import org.junit.Test

class PrayerStripTest {
    /** Three days with a prayer every 4 hours from 04:00, so Isha is at 20:00. */
    private val start = Instant.parse("2026-12-30T00:00:00Z")
    private val times = (0L..2L).flatMap { day ->
        Prayer.entries.map { PrayerTime(it, start + Duration.ofHours(day * 24 + 4 * (it.ordinal + 1))) }
    }

    private fun strip(at: String) = stripAt(Instant.parse(at), times)

    private fun progress(at: String) = strip(at).map { it.progress }

    @Test
    fun `the bar of the next prayer fills as its adhan gets closer`() {
        assertEquals(listOf(100, 50, 0, 0, 0), progress("2026-12-31T06:00:00Z"))
        assertEquals(listOf(100, 75, 0, 0, 0), progress("2026-12-31T07:00:00Z"))
    }

    @Test
    fun `a bar is full exactly at its adhan`() =
        assertEquals(listOf(100, 100, 0, 0, 0), progress("2026-12-31T08:00:00Z"))

    @Test
    fun `the day stays on screen during the adhan of isha`() =
        assertEquals(listOf(100, 100, 100, 100, 100), progress("2026-12-31T20:05:00Z"))

    @Test
    fun `after isha the strip shows the coming day`() {
        val strip = strip("2026-12-31T20:30:00Z")
        assertEquals(Instant.parse("2027-01-01T04:00:00Z"), strip.first().at)
        assertEquals(listOf(6, 0, 0, 0, 0), strip.map { it.progress })
    }

    @Test
    fun `after midnight the strip shows the same day as before midnight`() =
        assertEquals(
            strip("2026-12-31T23:59:00Z").map { it.at },
            strip("2027-01-01T00:01:00Z").map { it.at },
        )

    @Test
    fun `the prayers are always in order from fajr to isha`() =
        assertEquals(Prayer.entries, strip("2026-12-31T13:00:00Z").map { it.prayer })
}
