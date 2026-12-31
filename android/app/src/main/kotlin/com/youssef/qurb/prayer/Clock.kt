package com.youssef.qurb.prayer

import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.time.format.DecimalStyle
import java.util.Locale

private val CLOCK = arabic("h:mm a")
private val SHORT_CLOCK = arabic("h:mm")

/** The time as the app shows it, with ص or م. */
fun clock(at: Instant, zone: ZoneId): String = CLOCK.format(at.atZone(zone))

/** The time without ص or م, where the five prayers are listed. */
fun shortClock(at: Instant, zone: ZoneId): String = SHORT_CLOCK.format(at.atZone(zone))

/** The locale alone does not change the digits. */
internal fun arabic(pattern: String): DateTimeFormatter =
    DateTimeFormatter.ofPattern(pattern, Locale.forLanguageTag("ar-EG"))
        .withDecimalStyle(DecimalStyle.STANDARD.withZeroDigit('٠'))
