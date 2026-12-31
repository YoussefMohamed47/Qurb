package com.youssef.qurb.prayer

import com.batoulapps.adhan2.CalculationMethod
import java.time.Duration
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** 2026-12-31 is a Thursday. */
class ExtraTimeTest {
    private val cairo = ZoneId.of("Africa/Cairo")
    private val calculator =
        PrayerCalculator(30.0444, 31.2357, CalculationMethod.EGYPTIAN, emptyMap())

    private fun at(date: String, prayer: Prayer): Instant =
        calculator.timesFor(LocalDate.parse(date)).first { it.prayer == prayer }.at

    private fun strip(now: Instant, zone: ZoneId = cairo) =
        stripAt(now, calculator.timesAround(now, zone))

    private fun extras(now: Instant, zone: ZoneId = cairo) =
        calculator.extraTimesOf(strip(now, zone), zone)

    @Test
    fun `sunrise is between fajr and dhuhr, and duha follows it by 25 minutes`() {
        val now = at("2026-12-31", Prayer.ASR)
        val (sunrise, duha) = extras(now)
        assertEquals(listOf(ExtraTime.SUNRISE, ExtraTime.DUHA), extras(now).map { it.extra })
        assertTrue(sunrise.at > at("2026-12-31", Prayer.FAJR))
        assertTrue(duha.at < at("2026-12-31", Prayer.DHUHR))
        assertEquals(Duration.ofMinutes(25), Duration.between(sunrise.at, duha.at))
    }

    @Test
    fun `after isha they belong to the coming day, like the strip`() {
        val sunrise = extras(at("2026-12-31", Prayer.ISHA) + Duration.ofMinutes(30)).first().at
        assertEquals(LocalDate.parse("2027-01-01"), sunrise.atZone(cairo).toLocalDate())
    }

    @Test
    fun `a phone in another time zone gets the same sunrise and duha`() {
        val now = at("2026-12-31", Prayer.ASR)
        for (zone in listOf("Asia/Tokyo", "America/Los_Angeles", "Pacific/Kiritimati")) {
            assertEquals(zone, extras(now), extras(now, ZoneId.of(zone)))
        }
    }

    @Test
    fun `after isha on thursday dhuhr is already jumuah`() {
        val dhuhr = strip(at("2026-12-31", Prayer.ISHA) + Duration.ofMinutes(30))[1]
        assertTrue(isJumuah(dhuhr.prayer, dhuhr.at, cairo))
    }

    @Test
    fun `during the adhan of isha on thursday dhuhr is still dhuhr`() {
        val dhuhr = strip(at("2026-12-31", Prayer.ISHA))[1]
        assertFalse(isJumuah(dhuhr.prayer, dhuhr.at, cairo))
    }

    @Test
    fun `after isha on friday dhuhr is dhuhr again`() {
        val dhuhr = strip(at("2027-01-01", Prayer.ISHA) + Duration.ofMinutes(30))[1]
        assertFalse(isJumuah(dhuhr.prayer, dhuhr.at, cairo))
    }

    @Test
    fun `dhuhr of a friday is called jumuah`() {
        val dhuhr = at("2027-01-01", Prayer.DHUHR)
        assertEquals("الجمعة", plain(prayerName(Prayer.DHUHR, dhuhr, cairo)))
    }

    private fun items(now: Instant, vararg chosen: ExtraTime) =
        extraItemsAt(now, strip(now), extras(now), chosen.toSet())

    /** What the Now Bar counts to at [now], with [chosen] switched on. */
    private fun nowBar(now: Instant, vararg chosen: ExtraTime): ExtraItem? {
        val state = stateAt(now, calculator.timesAround(now, cairo))
        return extraCountdownAt(now, state, items(now, *chosen))
    }

    private val both = ExtraTime.entries.toTypedArray()
    private val sunrise = extras(at("2026-12-31", Prayer.ASR)).first().at
    private val duha = sunrise + DUHA_AFTER_SUNRISE

    @Test
    fun `the now bar counts to sunrise, then to duha, then to dhuhr`() {
        assertEquals(ExtraTime.SUNRISE, nowBar(sunrise.minusSeconds(1), *both)?.extra)
        assertEquals(ExtraTime.DUHA, nowBar(sunrise, *both)?.extra)
        assertEquals(null, nowBar(duha, *both))
    }

    @Test
    fun `the now bar counts to no time that was not chosen`() {
        assertEquals(null, nowBar(sunrise.minusSeconds(1)))
        assertEquals(ExtraTime.DUHA, nowBar(sunrise.minusSeconds(1), ExtraTime.DUHA)?.extra)
    }

    @Test
    fun `the adhan of fajr stays on screen before the countdown to sunrise`() {
        val fajr = at("2026-12-31", Prayer.FAJR)
        assertEquals(null, nowBar(fajr, *both))
        assertEquals(ExtraTime.SUNRISE, nowBar(fajr + ADHAN_DURATION, *both)?.extra)
    }

    @Test
    fun `after isha the now bar counts to fajr, not to the coming sunrise`() =
        assertEquals(null, nowBar(at("2026-12-31", Prayer.ISHA) + Duration.ofMinutes(30), *both))

    @Test
    fun `the bar of duha starts at sunrise`() {
        assertEquals(listOf(100, 0), items(sunrise, *both).map { it.progress })
        assertEquals(
            listOf(100, 80),
            items(sunrise + Duration.ofMinutes(20), *both).map { it.progress },
        )
    }

    @Test
    fun `the bar of sunrise starts at fajr`() {
        val fajr = at("2026-12-31", Prayer.FAJR)
        val middle = fajr + Duration.between(fajr, sunrise).dividedBy(2)
        assertEquals(listOf(0, 0), items(fajr, *both).map { it.progress })
        assertEquals(listOf(50, 0), items(middle, *both).map { it.progress })
    }

    @Test
    fun `the bar of duha starts at fajr when sunrise is not chosen`() {
        val fajr = at("2026-12-31", Prayer.FAJR)
        val middle = fajr + Duration.between(fajr, duha).dividedBy(2)
        assertEquals(listOf(50), items(middle, ExtraTime.DUHA).map { it.progress })
    }

    @Test
    fun `the bars stay full until isha and start again for the coming day`() {
        val isha = at("2026-12-31", Prayer.ISHA)
        assertEquals(listOf(100, 100), items(isha, *both).map { it.progress })
        assertEquals(
            listOf(0, 0),
            items(isha + Duration.ofMinutes(30), *both).map { it.progress },
        )
    }

    @Test
    fun `the next alarm is at sunrise only when the now bar counts to it`() {
        val now = sunrise.minusSeconds(60)
        val state = stateAt(now, calculator.timesAround(now, cairo))
        assertEquals(sunrise, nowBarChangesAt(state, nowBar(now, *both)))
        assertEquals(at("2026-12-31", Prayer.DHUHR), nowBarChangesAt(state, nowBar(now)))
    }

    @Test
    fun `the next prayer after fajr is dhuhr, never sunrise or duha`() {
        for (now in listOf(sunrise.minusSeconds(60), sunrise, duha)) {
            assertEquals(Prayer.DHUHR, stateAt(now, calculator.timesAround(now, cairo)).next.prayer)
        }
    }

    @Test
    fun `the ring shows sunrise until it comes, and then duha for the rest of the day`() {
        val day = items(sunrise, *both)
        assertEquals(ExtraTime.SUNRISE, nearestExtra(sunrise.minusSeconds(1), day)?.extra)
        assertEquals(ExtraTime.DUHA, nearestExtra(sunrise, day)?.extra)
        assertEquals(ExtraTime.DUHA, nearestExtra(at("2026-12-31", Prayer.ASR), day)?.extra)
    }

    @Test
    fun `no other prayer of a friday is jumuah`() {
        val friday = calculator.timesFor(LocalDate.parse("2027-01-01"))
        assertEquals(
            listOf(Prayer.DHUHR),
            friday.filter { isJumuah(it.prayer, it.at, cairo) }.map { it.prayer },
        )
    }
}
