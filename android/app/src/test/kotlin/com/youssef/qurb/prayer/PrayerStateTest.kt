package com.youssef.qurb.prayer

import com.batoulapps.adhan2.CalculationMethod
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

private val CAIRO: ZoneId = ZoneId.of("Africa/Cairo")

class PrayerStateTest {
    private val calculator = calculator()

    private fun calculator(offsets: Map<Prayer, Int> = emptyMap()) =
        PrayerCalculator(30.0444, 31.2357, CalculationMethod.EGYPTIAN, offsets)

    private fun at(date: String, prayer: Prayer): Instant =
        calculator.timesFor(LocalDate.parse(date)).first { it.prayer == prayer }.at

    private fun state(now: Instant, zone: ZoneId = CAIRO) =
        stateAt(now, calculator.timesAround(now, zone))

    private fun minutes(value: Long) = Duration.ofMinutes(value)

    @Test
    fun `before fajr the next prayer is today's fajr`() {
        val fajr = at("2026-12-31", Prayer.FAJR)
        assertEquals(PrayerState.Countdown(PrayerTime(Prayer.FAJR, fajr)), state(fajr - minutes(60)))
    }

    @Test
    fun `between dhuhr and asr the next prayer is asr`() {
        val asr = at("2026-12-31", Prayer.ASR)
        assertEquals(PrayerState.Countdown(PrayerTime(Prayer.ASR, asr)), state(asr - minutes(1)))
    }

    @Test
    fun `the adhan state starts exactly at the adhan`() {
        val asr = at("2026-12-31", Prayer.ASR)
        val expected = PrayerState.AdhanNow(
            PrayerTime(Prayer.ASR, asr),
            PrayerTime(Prayer.MAGHRIB, at("2026-12-31", Prayer.MAGHRIB)),
        )
        assertEquals(expected, state(asr))
    }

    @Test
    fun `the adhan state is still on at 9 minutes 59 seconds`() {
        val asr = at("2026-12-31", Prayer.ASR)
        assertTrue(state(asr + minutes(10).minusSeconds(1)) is PrayerState.AdhanNow)
    }

    @Test
    fun `the countdown starts again at 10 minutes`() {
        val asr = at("2026-12-31", Prayer.ASR)
        val maghrib = PrayerTime(Prayer.MAGHRIB, at("2026-12-31", Prayer.MAGHRIB))
        assertEquals(PrayerState.Countdown(maghrib), state(asr + minutes(10)))
    }

    @Test
    fun `the alarm is set for the adhan and then for the end of the adhan state`() {
        val asr = at("2026-12-31", Prayer.ASR)
        assertEquals(asr, state(asr - minutes(5)).changesAt)
        assertEquals(asr + minutes(10), state(asr).changesAt)
    }

    @Test
    fun `after isha the next prayer is tomorrow's fajr, across a new year`() {
        val afterIsha = at("2026-12-31", Prayer.ISHA) + minutes(30)
        val fajr = PrayerTime(Prayer.FAJR, at("2027-01-01", Prayer.FAJR))
        assertEquals(PrayerState.Countdown(fajr), state(afterIsha))
    }

    @Test
    fun `after midnight the next prayer is still the same fajr`() {
        val midnight = LocalDate.parse("2027-02-01").atStartOfDay(CAIRO).toInstant()
        val fajr = PrayerTime(Prayer.FAJR, at("2027-02-01", Prayer.FAJR))
        assertEquals(PrayerState.Countdown(fajr), state(midnight))
    }

    @Test
    fun `an alarm that is hours late still gives the right prayer`() {
        val late = at("2026-12-31", Prayer.DHUHR) + minutes(240)
        assertEquals(Prayer.MAGHRIB, state(late).next.prayer)
    }

    @Test
    fun `changing the time zone does not change the next prayer`() {
        val now = at("2026-12-31", Prayer.MAGHRIB) - minutes(20)
        for (zone in listOf("Asia/Tokyo", "America/Los_Angeles", "Pacific/Kiritimati")) {
            assertEquals(state(now), state(now, ZoneId.of(zone)))
        }
    }
}

class PrayerCalculatorTest {
    private val date = LocalDate.parse("2026-12-31")

    private fun times(offsets: Map<Prayer, Int> = emptyMap(), on: LocalDate = date) =
        PrayerCalculator(30.0444, 31.2357, CalculationMethod.EGYPTIAN, offsets).timesFor(on)

    @Test
    fun `the five prayers are in order`() {
        assertEquals(Prayer.entries, times().map { it.prayer })
        assertEquals(times().sortedBy { it.at }, times())
    }

    @Test
    fun `an offset moves its own prayer once and no other`() {
        val moved = times(mapOf(Prayer.ASR to 3))
        for ((before, after) in times().zip(moved)) {
            val expected = if (before.prayer == Prayer.ASR) 3L else 0L
            assertEquals(expected, Duration.between(before.at, after.at).toMinutes())
        }
    }

    @Test
    fun `dhuhr stays near solar noon across the daylight saving changes`() {
        // Egypt moves to UTC+3 on the last Friday of April and back after the last Thursday of October.
        for (start in listOf("2027-04-29", "2027-10-28")) {
            val before = LocalDate.parse(start)
            val gap = Duration.between(
                times(on = before).first { it.prayer == Prayer.DHUHR }.at,
                times(on = before.plusDays(1)).first { it.prayer == Prayer.DHUHR }.at,
            )
            assertTrue("$start: $gap", (gap - Duration.ofHours(24)).abs() <= Duration.ofMinutes(1))
        }
    }
}
