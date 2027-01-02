package com.youssef.qurb.adhan

import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import com.youssef.qurb.prayer.isJumuah
import java.time.ZoneId

/** The Friday prayer in [VirtueHadith.prayers]. The others have the names of `Prayer`. */
private const val JUMUAH = "JUMUAH"

/** A hadith about the virtue of prayer, and the [prayers] it is shown with. */
data class VirtueHadith(val hadith: Hadith, val prayers: Set<String>)

/**
 * The text for the notification of [adhan], or null without one. The texts of a prayer take turns by the day, so
 * the notification keeps its text when the adhan ends. Two prayers of one day start at different places.
 */
fun virtueOf(adhan: PrayerTime, zone: ZoneId, all: List<VirtueHadith>): Hadith? {
    val name = if (isJumuah(adhan.prayer, adhan.at, zone)) JUMUAH else adhan.prayer.name
    val day = adhan.at.atZone(zone).toLocalDate().plusDays(adhan.prayer.ordinal.toLong())
    return hadithOf(day, all.filter { name in it.prayers }.map { it.hadith })
}

/** The prayers that get no notification: without the adhan, one still comes for the hadith. */
fun silencedPrayers(adhanOff: Set<Prayer>, virtueOff: Set<Prayer>): Set<Prayer> = adhanOff intersect virtueOff

/** The line of the closed adhan notification: the hadith itself, so it is seen without opening it. */
fun closedText(voiceLine: String?, virtue: Hadith?): String? = virtue?.text ?: voiceLine

/** Who narrated [hadith] and its grade, for the places where its text is cut. */
fun gradingOf(hadith: Hadith): String = "${hadith.attribution}، ${hadith.grade}"
