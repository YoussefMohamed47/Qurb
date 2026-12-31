package com.youssef.qurb.adhan

import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import java.time.Duration
import java.time.Instant

/** An adhan older than this is over, so a late alarm or a reboot does not sound it. */
val ADHAN_LATE_LIMIT: Duration = Duration.ofMinutes(5)

/**
 * A new place or a new setting moves an adhan by some minutes, and it is still the same adhan. Two
 * different ones are always further apart than this.
 */
private val SAME_ADHAN: Duration = Duration.ofMinutes(30)

/**
 * The adhan to announce at [now], or null. [lastAnnounced] is the time of the adhan that was announced
 * last, and [off] holds the prayers that the user switched off.
 */
fun adhanToAnnounce(
    now: Instant,
    times: List<PrayerTime>,
    lastAnnounced: Instant,
    off: Set<Prayer> = emptySet(),
): PrayerTime? {
    val current = times.lastOrNull { it.at <= now } ?: return null
    return current.takeUnless { isLate(now, it.at) || isSameTime(lastAnnounced, it.at) || it.prayer in off }
}

fun isLate(now: Instant, at: Instant): Boolean = now >= at + ADHAN_LATE_LIMIT

fun isSameTime(announced: Instant, at: Instant): Boolean =
    Duration.between(announced, at).abs() < SAME_ADHAN
