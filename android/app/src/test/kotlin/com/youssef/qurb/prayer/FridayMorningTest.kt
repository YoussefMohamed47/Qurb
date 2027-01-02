package com.youssef.qurb.prayer

import com.batoulapps.adhan2.CalculationMethod
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** 2027-01-01 is a Friday. */
class FridayMorningTest {
    private val cairo = ZoneId.of("Africa/Cairo")
    private val calculator =
        PrayerCalculator(30.0444, 31.2357, CalculationMethod.EGYPTIAN, emptyMap())

    private fun at(date: String, prayer: Prayer): Instant =
        calculator.timesFor(LocalDate.parse(date)).first { it.prayer == prayer }.at

    private fun isFridayMorningAt(now: Instant) =
        isFridayMorning(now, calculator.timesAround(now, cairo), cairo)

    @Test
    fun `it begins at fajr`() = assertTrue(isFridayMorningAt(at("2027-01-01", Prayer.FAJR)))

    @Test
    fun `the night before fajr is not in it`() =
        assertFalse(isFridayMorningAt(at("2027-01-01", Prayer.FAJR).minusSeconds(1)))

    @Test
    fun `it lasts until dhuhr`() =
        assertTrue(isFridayMorningAt(at("2027-01-01", Prayer.DHUHR).minusSeconds(1)))

    @Test
    fun `dhuhr is not in it`() = assertFalse(isFridayMorningAt(at("2027-01-01", Prayer.DHUHR)))

    @Test
    fun `the morning of another day is not in it`() =
        assertFalse(isFridayMorningAt(at("2026-12-31", Prayer.FAJR)))
}
