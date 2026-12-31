package com.youssef.qurb.prayer

import java.time.Duration
import java.time.Instant

val ADHAN_DURATION: Duration = Duration.ofMinutes(10)

/** What the Now Bar shows at one moment. */
sealed interface PrayerState {
    val next: PrayerTime

    /** The prayer on screen: the one whose adhan is now, or the next one. */
    val shown: PrayerTime

    /** When the Now Bar has to change. */
    val changesAt: Instant

    data class Countdown(override val next: PrayerTime) : PrayerState {
        override val shown: PrayerTime get() = next
        override val changesAt: Instant get() = next.at
    }

    data class AdhanNow(val current: PrayerTime, override val next: PrayerTime) : PrayerState {
        override val shown: PrayerTime get() = current
        override val changesAt: Instant get() = minOf(current.at + ADHAN_DURATION, next.at)
    }
}

/** Depends only on [now], so a late or lost alarm cannot leave a wrong state behind. */
fun stateAt(now: Instant, times: List<PrayerTime>): PrayerState {
    val next = times.first { it.at > now }
    val current = times.lastOrNull { it.at <= now }
    return if (current != null && now < current.at + ADHAN_DURATION) {
        PrayerState.AdhanNow(current, next)
    } else {
        PrayerState.Countdown(next)
    }
}
