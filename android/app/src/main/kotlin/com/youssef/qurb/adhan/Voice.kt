package com.youssef.qurb.adhan

import com.youssef.qurb.prayer.Prayer
import kotlin.random.Random

/**
 * The adhans the user can choose from. All of them are Islamweb recordings for personal use, and must be
 * replaced before any publishing. See docs/ADHAN_PLAN.md. [isFajr] marks the adhan of Fajr, whose words differ.
 */
enum class Voice(val arabicName: String, val recording: String, val isFajr: Boolean = false) {
    ALI_MULLA("علي بن أحمد ملا، الحرم المكي", "adhan_ali_mulla"),
    HADRAWI("فاروق حضراوي، الحرم المكي", "adhan_hadrawi"),
    FAIDAH("نايف فيده، الحرم المكي", "adhan_faidah"),
    RAML("محمد خليل رمل، الحرم المكي", "adhan_raml"),
    BUKHARI("عصام بخاري، الحرم المدني", "adhan_bukhari"),
    REFAAT("محمد رفعت", "adhan_refaat"),
    MUSTAFA_ISMAIL("مصطفى إسماعيل", "adhan_mustafa_ismail"),
    ABDULBASIT("عبد الباسط عبد الصمد", "adhan_abdulbasit"),
    MINSHAWI("محمد صديق المنشاوي", "adhan_minshawi"),
    HUSARY("محمود خليل الحصري", "adhan_husary"),
    ALBANNA("محمود علي البنا", "adhan_albanna"),
    SHUAISHA("أبو العينين شعيشع", "adhan_shuaisha"),
    FAJR_ABDULBASIT("عبد الباسط عبد الصمد", "adhan_fajr_abdulbasit", isFajr = true),
    FAJR_MAKKAH("الحرم المكي", "adhan_fajr_makkah", isFajr = true),
    FAJR_MADINAH("الحرم المدني", "adhan_fajr_madinah", isFajr = true),
}

/**
 * The voice for the adhan of [prayer], or null when the app has none for it. A null [choice] means random,
 * and so does a voice that this build does not have.
 */
fun voiceFor(prayer: Prayer, choice: Voice?, available: List<Voice>, random: Random): Voice? {
    val voices = available.filter { it.isFajr == (prayer == Prayer.FAJR) }
    return voices.find { it == choice } ?: voices.randomOrNull(random)
}
