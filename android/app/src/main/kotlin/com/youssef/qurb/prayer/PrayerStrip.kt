package com.youssef.qurb.prayer

import java.time.Duration
import java.time.Instant

/** One of the five prayers, and how full its bar is: 0 at the prayer before it, 100 at its adhan. */
data class StripItem(val prayer: Prayer, val at: Instant, val progress: Int)

/**
 * Fajr to Isha of the day being shown. After Isha this is the coming day. [times] must be in order
 * and whole days, as [PrayerCalculator.timesAround] returns them.
 */
fun stripAt(now: Instant, times: List<PrayerTime>): List<StripItem> {
    // Isha stays on its own day until its adhan state ends.
    val shown = stateAt(now, times).shown
    val fajr = times.indexOf(shown) - shown.prayer.ordinal
    return Prayer.entries.indices.map { index ->
        val time = times[fajr + index]
        val before = times.getOrNull(fajr + index - 1)
        StripItem(time.prayer, time.at, progress(now, before?.at, time.at))
    }
}

internal fun progress(now: Instant, from: Instant?, to: Instant): Int = when {
    now >= to -> 100
    from == null || now <= from -> 0
    else -> (Duration.between(from, now).toMillis() * 100 / Duration.between(from, to).toMillis()).toInt()
}
