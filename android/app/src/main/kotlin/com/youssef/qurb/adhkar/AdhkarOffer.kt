package com.youssef.qurb.adhkar

import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import java.time.Duration
import java.time.Instant

/** The adhkar that the Now Bar offers. [reading] is the name of the chapter in the app (`Reading.key` in Dart). */
enum class AdhkarOffer(val reading: String) {
    AFTER_PRAYER("afterPrayer"),
    MORNING("morning"),
    EVENING("evening"),
}

/** The prayer itself comes first. */
private val AFTER_PRAYER_STARTS: Duration = Duration.ofMinutes(15)
private val AFTER_PRAYER_ENDS: Duration = Duration.ofMinutes(60)

/**
 * What to offer at [now], or null: the after-prayer adhkar first, then those of the morning until [sunrise],
 * or those of the evening until Maghrib. [sunrise] is null when it is not known.
 */
fun offerAt(now: Instant, times: List<PrayerTime>, sunrise: Instant?): AdhkarOffer? {
    val current = times.lastOrNull { it.at <= now } ?: return null
    val since = Duration.between(current.at, now)
    return when {
        since < AFTER_PRAYER_STARTS -> null
        since < AFTER_PRAYER_ENDS -> AdhkarOffer.AFTER_PRAYER
        current.prayer == Prayer.FAJR && sunrise != null && now < sunrise -> AdhkarOffer.MORNING
        current.prayer == Prayer.ASR -> AdhkarOffer.EVENING
        else -> null
    }
}
