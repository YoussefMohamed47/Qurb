package com.youssef.qurb.prayer

import java.time.DayOfWeek
import java.time.Instant
import java.time.ZoneId

enum class Prayer(val arabicName: String) {
    FAJR("الفَجْر"),
    DHUHR("الظُّهْر"),
    ASR("العَصْر"),
    MAGHRIB("المَغْرِب"),
    ISHA("العِشاء"),
    ;

    /** Without tashkeel, for small text. */
    val plainName: String = arabicName.filterNot { it in '\u064B'..'\u0652' }
}

data class PrayerTime(val prayer: Prayer, val at: Instant)

/**
 * Whether the [prayer] at [at] is Dhuhr of a Friday, which is shown as الجمعة. Its own date decides, not
 * today's: after Isha on Thursday the coming Friday is already on screen.
 */
fun isJumuah(prayer: Prayer, at: Instant, zone: ZoneId): Boolean =
    prayer == Prayer.DHUHR && at.atZone(zone).dayOfWeek == DayOfWeek.FRIDAY

/** The name of [prayer] at [at], the way it is shown. */
fun prayerName(prayer: Prayer, at: Instant, zone: ZoneId): String =
    if (isJumuah(prayer, at, zone)) "الجُمُعة" else prayer.arabicName
