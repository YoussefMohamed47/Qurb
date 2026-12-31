package com.youssef.qurb.adhkar

import com.youssef.qurb.adhan.isLate
import com.youssef.qurb.quran.lettersOf
import com.youssef.qurb.quran.turnOf
import java.time.Duration
import java.time.Instant
import java.time.ZoneId
import java.time.temporal.ChronoUnit

/** An open notification shows only some lines, so a longer dhikr stays in the app. */
private const val MAX_LETTERS = 300

private val HOUR: Duration = Duration.ofHours(1)

/** The start of the local hour around [now]. Not every time zone is a whole number of hours from UTC. */
fun hourOf(now: Instant, zone: ZoneId): Instant =
    now.atZone(zone).truncatedTo(ChronoUnit.HOURS).toInstant()

/** When the phone has to wake for the next dhikr. */
fun nextHourAfter(now: Instant, zone: ZoneId): Instant = hourOf(now, zone) + HOUR

/**
 * The hour to post a dhikr for at [now], or null. [lastPosted] is the hour of the last one. An hour that
 * started long ago gets none: its dhikr would come at a strange time.
 */
fun hourToPost(now: Instant, zone: ZoneId, lastPosted: Instant): Instant? =
    hourOf(now, zone).takeUnless { it == lastPosted || isLate(now, it) }

/** The dhikr of [hour]. Nothing else decides it, and all of them pass before one repeats. */
fun dhikrOfHour(hour: Instant, all: List<Dhikr>): Dhikr? =
    all.filter { lettersOf(it.text) <= MAX_LETTERS }
        .takeIf { it.isNotEmpty() }
        ?.let { turnOf(Math.floorDiv(hour.epochSecond, HOUR.seconds), it) }
