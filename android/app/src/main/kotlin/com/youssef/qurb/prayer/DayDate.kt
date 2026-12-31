package com.youssef.qurb.prayer

import java.time.LocalDate
import java.time.chrono.HijrahDate
import java.time.temporal.ChronoField

/** A part of the date that the user can hide. */
enum class DatePart { DAY, GREGORIAN, HIJRI }

/** The largest correction of the Hijri date, in days, to either side. */
const val MAX_HIJRI_ADJUSTMENT = 2

private val WEEKDAY = arabic("EEEE")
private val GREGORIAN_DATE = arabic("d MMMM yyyy")
private val HIJRI_MONTHS = listOf(
    "محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى", "جمادى الآخرة",
    "رجب", "شعبان", "رمضان", "شوال", "ذو القعدة", "ذو الحجة",
)

/**
 * The parts of [date] as text. The Hijri date is the calculated Umm al-Qura one, so a local moon
 * sighting can differ from it: [hijriAdjustment] days correct that. It changes at midnight.
 */
fun datePartsOf(date: LocalDate, hijriAdjustment: Int): Map<DatePart, String> = mapOf(
    DatePart.DAY to WEEKDAY.format(date),
    DatePart.GREGORIAN to GREGORIAN_DATE.format(date),
    DatePart.HIJRI to hijri(HijrahDate.from(date.plusDays(hijriAdjustment.toLong()))),
)

private fun hijri(date: HijrahDate): String {
    val month = HIJRI_MONTHS[date.get(ChronoField.MONTH_OF_YEAR) - 1]
    val day = arabicDigits(date.get(ChronoField.DAY_OF_MONTH))
    return "$day $month ${arabicDigits(date.get(ChronoField.YEAR_OF_ERA))}"
}

internal fun arabicDigits(number: Int): String =
    number.toString().map { '٠' + (it - '0') }.joinToString("")
