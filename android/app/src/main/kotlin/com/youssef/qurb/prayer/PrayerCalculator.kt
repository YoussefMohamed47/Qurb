package com.youssef.qurb.prayer

import com.batoulapps.adhan2.CalculationMethod
import com.batoulapps.adhan2.Coordinates
import com.batoulapps.adhan2.PrayerAdjustments
import com.batoulapps.adhan2.PrayerTimes
import com.batoulapps.adhan2.data.DateComponents
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

/** The only place that calculates prayer times. */
class PrayerCalculator(
    latitude: Double,
    longitude: Double,
    method: CalculationMethod,
    offsetMinutes: Map<Prayer, Int>,
) {
    private val coordinates = Coordinates(latitude, longitude)
    private val parameters = method.parameters.copy(
        prayerAdjustments = PrayerAdjustments(
            fajr = offsetMinutes[Prayer.FAJR] ?: 0,
            dhuhr = offsetMinutes[Prayer.DHUHR] ?: 0,
            asr = offsetMinutes[Prayer.ASR] ?: 0,
            maghrib = offsetMinutes[Prayer.MAGHRIB] ?: 0,
            isha = offsetMinutes[Prayer.ISHA] ?: 0,
        ),
    )

    fun timesFor(date: LocalDate): List<PrayerTime> {
        val times = calculate(date)
        return listOf(
            Prayer.FAJR to times.fajr,
            Prayer.DHUHR to times.dhuhr,
            Prayer.ASR to times.asr,
            Prayer.MAGHRIB to times.maghrib,
            Prayer.ISHA to times.isha,
        ).map { (prayer, at) -> PrayerTime(prayer, Instant.ofEpochMilli(at.toEpochMilliseconds())) }
    }

    /** Sunrise and Duha of the day in [strip], which starts with Fajr and Dhuhr. */
    fun extraTimesOf(strip: List<StripItem>, zone: ZoneId): List<ExtraTimeAt> {
        val (fajr, dhuhr) = strip
        val day = dhuhr.at.atZone(zone).toLocalDate()
        // The days around it, for a phone whose time zone does not match its location.
        return (-1L..1L).flatMap { extraTimesFor(day.plusDays(it)) }
            .filter { it.at > fajr.at && it.at < dhuhr.at }
    }

    private fun extraTimesFor(date: LocalDate): List<ExtraTimeAt> {
        val sunrise = Instant.ofEpochMilli(calculate(date).sunrise.toEpochMilliseconds())
        return listOf(
            ExtraTimeAt(ExtraTime.SUNRISE, sunrise),
            ExtraTimeAt(ExtraTime.DUHA, sunrise + DUHA_AFTER_SUNRISE),
        )
    }

    private fun calculate(date: LocalDate) = PrayerTimes(
        coordinates,
        DateComponents(date.year, date.monthValue, date.dayOfMonth),
        parameters,
    )

    /**
     * Times from yesterday to two days ahead. This covers the rollover after Isha, and a phone whose
     * time zone does not match its location.
     */
    fun timesAround(now: Instant, zone: ZoneId): List<PrayerTime> {
        val today = now.atZone(zone).toLocalDate()
        return (-1L..2L).flatMap { timesFor(today.plusDays(it)) }.sortedBy { it.at }
    }
}
