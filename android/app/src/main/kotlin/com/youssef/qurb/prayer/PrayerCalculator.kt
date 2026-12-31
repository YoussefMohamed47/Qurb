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
        val times = PrayerTimes(
            coordinates,
            DateComponents(date.year, date.monthValue, date.dayOfMonth),
            parameters,
        )
        return listOf(
            Prayer.FAJR to times.fajr,
            Prayer.DHUHR to times.dhuhr,
            Prayer.ASR to times.asr,
            Prayer.MAGHRIB to times.maghrib,
            Prayer.ISHA to times.isha,
        ).map { (prayer, at) -> PrayerTime(prayer, Instant.ofEpochMilli(at.toEpochMilliseconds())) }
    }

    /**
     * Times from yesterday to two days ahead. This covers the rollover after Isha, and a phone whose
     * time zone does not match its location.
     */
    fun timesAround(now: Instant, zone: ZoneId): List<PrayerTime> {
        val today = now.atZone(zone).toLocalDate()
        return (-1L..2L).flatMap { timesFor(today.plusDays(it)) }.sortedBy { it.at }
    }
}
