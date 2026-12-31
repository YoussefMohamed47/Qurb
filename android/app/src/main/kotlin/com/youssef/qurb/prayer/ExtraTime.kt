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
