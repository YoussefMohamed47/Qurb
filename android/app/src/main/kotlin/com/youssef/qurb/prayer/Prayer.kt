package com.youssef.qurb.prayer

import java.time.Instant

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
