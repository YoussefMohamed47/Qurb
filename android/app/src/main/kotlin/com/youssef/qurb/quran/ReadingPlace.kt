package com.youssef.qurb.quran

/** A transmitted reading of the Quran. The numbers of the ayat can differ between two. */
enum class Riwayah { HAFS }

/** Where the user stopped. An ayah and not a page, because pages depend on the print. */
data class ReadingPlace(val riwayah: Riwayah, val ayah: AyahRef) {
    /** Such as `HAFS|2|255`. */
    fun toText(): String = "${riwayah.name}|${ayah.surah}|${ayah.ayah}"

    companion object {
        /** Null when nothing was saved, or when it cannot be read. */
        fun fromText(text: String?): ReadingPlace? {
            val parts = text?.split('|')?.takeIf { it.size == 3 } ?: return null
            val riwayah = Riwayah.entries.find { it.name == parts[0] } ?: return null
            val surah = parts[1].toIntOrNull() ?: return null
            val ayah = parts[2].toIntOrNull() ?: return null
            return ReadingPlace(riwayah, AyahRef(surah, ayah))
        }
    }
}
