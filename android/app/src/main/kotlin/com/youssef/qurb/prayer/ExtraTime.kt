package com.youssef.qurb.prayer

import java.time.Duration
import java.time.Instant

/** A time that the user can choose to see beside the five prayers. It has no adhan. */
enum class ExtraTime(val arabicName: String) {
    SUNRISE("الشروق"),
    DUHA("الضحى"),
}

data class ExtraTimeAt(val extra: ExtraTime, val at: Instant)

/** Egypt's Dar al-Ifta puts the start of Duha about 25 minutes after sunrise. */
val DUHA_AFTER_SUNRISE: Duration = Duration.ofMinutes(25)

/** Like a [StripItem]: its bar goes from 0 at Fajr, or at the chosen time before it, to 100 at its own. */
data class ExtraItem(val extra: ExtraTime, val at: Instant, val progress: Int)

/** The [chosen] ones of [extras], which belong to the day in [strip]. */
fun extraItemsAt(
    now: Instant,
    strip: List<StripItem>,
    extras: List<ExtraTimeAt>,
    chosen: Set<ExtraTime>,
): List<ExtraItem> {
    var before = strip.firstOrNull()?.at
    return extras.filter { it.extra in chosen }.map { time ->
        ExtraItem(time.extra, time.at, progress(now, before, time.at)).also { before = time.at }
    }
}

/**
 * What the Now Bar counts to instead of the next prayer: the next of [items], if it comes first. Null
 * during an adhan state, which stays on screen.
 */
fun extraCountdownAt(now: Instant, state: PrayerState, items: List<ExtraItem>): ExtraItem? =
    if (state is PrayerState.Countdown) {
        items.firstOrNull { it.at > now && it.at < state.next.at }
    } else {
        null
    }

/** When the Now Bar has to change: at [extra] if it counts to one, or with the prayer [state]. */
fun nowBarChangesAt(state: PrayerState, extra: ExtraItem?): Instant = extra?.at ?: state.changesAt

/** The one time that a small widget has room for: the next of [items], or the last when all have come. */
fun nearestExtra(now: Instant, items: List<ExtraItem>): ExtraItem? =
    items.firstOrNull { it.at > now } ?: items.lastOrNull()
