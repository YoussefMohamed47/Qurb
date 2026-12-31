package com.youssef.qurb.adhkar

import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import java.time.Duration
import java.time.Instant
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class AdhkarOfferTest {
    private val fajr = Instant.parse("2026-12-31T03:18:00Z")
    private val sunrise = Instant.parse("2026-12-31T04:50:00Z")
    private val dhuhr = Instant.parse("2026-12-31T09:58:00Z")
    private val asr = Instant.parse("2026-12-31T12:46:00Z")
    private val maghrib = Instant.parse("2026-12-31T15:05:00Z")
    private val times = listOf(
        PrayerTime(Prayer.FAJR, fajr),
        PrayerTime(Prayer.DHUHR, dhuhr),
        PrayerTime(Prayer.ASR, asr),
        PrayerTime(Prayer.MAGHRIB, maghrib),
    )

    private fun offer(at: Instant, minutes: Long = 0, sun: Instant? = sunrise) =
        offerAt(at + Duration.ofMinutes(minutes), times, sun)

    @Test
    fun `nothing is offered during the prayer`() = assertNull(offer(dhuhr, 14))

    @Test
    fun `the after-prayer adhkar start 15 minutes after the adhan`() =
        assertEquals(AdhkarOffer.AFTER_PRAYER, offer(dhuhr, 15))

    @Test
    fun `they end an hour after the adhan`() = assertNull(offer(dhuhr, 60))

    @Test
    fun `the morning adhkar follow those of Fajr`() = assertEquals(AdhkarOffer.MORNING, offer(fajr, 60))

    @Test
    fun `the morning adhkar end at sunrise`() = assertNull(offer(sunrise))

    @Test
    fun `without a sunrise there is no morning offer`() = assertNull(offer(fajr, 60, sun = null))

    @Test
    fun `the evening adhkar stay until Maghrib`() = assertEquals(AdhkarOffer.EVENING, offer(maghrib, -1))

    @Test
    fun `the evening adhkar end at Maghrib`() = assertNull(offer(maghrib))
}
