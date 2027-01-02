package com.youssef.qurb.prayer

import java.time.Instant
import java.time.ZoneId

/** Whether [now] is on a Friday from its Fajr until its Dhuhr. [times] are the ones around [now], in order. */
fun isFridayMorning(now: Instant, times: List<PrayerTime>, zone: ZoneId): Boolean {
    val last = times.lastOrNull { it.at <= now }
    val next = times.firstOrNull { it.at > now }
    return last?.prayer == Prayer.FAJR && next != null && isJumuah(next.prayer, next.at, zone)
}
