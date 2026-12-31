package com.youssef.qurb.prayer

import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.time.format.DecimalStyle
import java.util.Locale

private val SHORT_CLOCK: DateTimeFormatter =
    DateTimeFormatter.ofPattern("h:mm", Locale.forLanguageTag("ar-EG"))
        // The locale alone does not change the digits.
        .withDecimalStyle(DecimalStyle.STANDARD.withZeroDigit('٠'))

/** The time without AM or PM, for the narrow columns of the five prayers. */
fun shortClock(at: Instant, zone: ZoneId): String = SHORT_CLOCK.format(at.atZone(zone))
