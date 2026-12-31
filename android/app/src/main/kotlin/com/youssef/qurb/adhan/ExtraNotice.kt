package com.youssef.qurb.adhan

import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.ExtraTimeAt
import java.time.Instant
import java.time.LocalDate

/**
 * The sunrise or Duha to notify about at [now], or null. [lastAnnounced] is the time of the last notification
 * of each. They are kept apart, because Duha comes only 25 minutes after sunrise.
 */
fun extraToAnnounce(
    now: Instant,
    extras: List<ExtraTimeAt>,
    lastAnnounced: (ExtraTime) -> Instant,
    off: Set<ExtraTime>,
): ExtraTimeAt? {
    val current = extras.lastOrNull { it.at <= now } ?: return null
    return current.takeUnless {
        isLate(now, it.at) || isSameTime(lastAnnounced(it.extra), it.at) || it.extra in off
    }
}

/** When the phone has to wake for the next notification of sunrise or Duha. Null when none is left today. */
fun nextExtraNotice(now: Instant, extras: List<ExtraTimeAt>, off: Set<ExtraTime>): Instant? =
    extras.firstOrNull { it.at > now && it.extra !in off }?.at

/** A text with its source. It is never shown without its [attribution] and [grade]. */
data class Hadith(val text: String, val attribution: String, val grade: String)

/** The texts take turns, one each day. */
fun hadithOf(day: LocalDate, hadiths: List<Hadith>): Hadith? =
    if (hadiths.isEmpty()) null else hadiths[Math.floorMod(day.toEpochDay(), hadiths.size)]
