package com.youssef.qurb.adhkar

import java.time.Instant
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class HourlyDhikrTest {
    private val cairo = ZoneId.of("Africa/Cairo")
    private val nine = Instant.parse("2026-12-31T07:00:00Z")

    private fun toPost(now: Instant, last: Instant = Instant.EPOCH, zone: ZoneId = cairo) =
        hourToPost(now, zone, last)

    @Test
    fun `the hour is posted at its start`() = assertEquals(nine, toPost(nine))

    @Test
    fun `a second refresh in the hour posts nothing`() =
        assertNull(toPost(nine.plusSeconds(60), last = nine))

    @Test
    fun `an hour that started 5 minutes ago is not posted`() = assertNull(toPost(nine.plusSeconds(300)))

    @Test
    fun `a new hour is posted after a clock set back`() =
        assertEquals(nine, toPost(nine, last = nine.plusSeconds(7200)))

    @Test
    fun `the next hour goes over midnight`() = assertEquals(
        Instant.parse("2026-12-31T22:00:00Z"),
        nextHourAfter(Instant.parse("2026-12-31T21:30:00Z"), cairo),
    )

    @Test
    fun `at the start of an hour the next one is an hour later`() =
        assertEquals(nine.plusSeconds(3600), nextHourAfter(nine, cairo))

    @Test
    fun `a time zone with half an hour has its own hours`() = assertEquals(
        Instant.parse("2026-12-31T07:30:00Z"),
        nextHourAfter(nine, ZoneId.of("Asia/Kolkata")),
    )

    @Test
    fun `the hour that comes twice in autumn has two adhkar`() {
        // Cairo goes from 24:00 back to 23:00 on 2026-10-29.
        val first = Instant.parse("2026-10-29T20:00:00Z")
        assertEquals(first.plusSeconds(3600), nextHourAfter(first, cairo))
        assertEquals(first.plusSeconds(3600), toPost(first.plusSeconds(3600), last = first))
    }

    @Test
    fun `without adhkar nothing is posted`() = assertNull(dhikrOfHour(nine, emptyList()))
}
