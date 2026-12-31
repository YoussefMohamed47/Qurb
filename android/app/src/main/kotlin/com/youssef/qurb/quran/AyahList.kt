package com.youssef.qurb.quran

/**
 * False until Youssef has reviewed the list and compared it with a printed Madinah Mushaf (ADR-0002).
 * The widget shows no ayah before that.
 */
const val IS_AYAH_LIST_REVIEWED = false

/** Short enough for the 2x2 size. */
val SHORT_AYAT: List<AyahRef> = refsOf(
    "2:152", "7:199", "11:115", "14:41", "16:128", "21:107", "23:118", "33:3",
    "33:41", "51:56", "55:60", "73:8", "87:14", "93:5", "94:6", "99:7",
)

/** All of them. The list with its text is in docs/AYAH_WIDGET_PLAN.md. */
val ALL_AYAT: List<AyahRef> = SHORT_AYAT + refsOf(
    "2:153", "3:8", "3:139", "3:200", "6:162", "7:56", "9:51", "13:28",
    "14:7", "14:40", "16:18", "17:80", "18:46", "20:14", "20:132", "25:58",
    "29:69", "33:56", "40:60", "42:19", "47:7", "49:10", "50:16", "59:18",
    "64:11", "67:13",
)

private fun refsOf(vararg refs: String): List<AyahRef> = refs.map {
    AyahRef(it.substringBefore(':').toInt(), it.substringAfter(':').toInt())
}
