package com.youssef.qurb.adhkar

import java.time.LocalDate

/**
 * How often each dhikr was said on [day]: by the key of the reading, then by the number of the dhikr.
 * It starts again the next day.
 */
data class AdhkarProgress(
    val day: LocalDate,
    val done: Map<String, Map<Int, Int>> = emptyMap(),
) {
    fun with(key: String, counts: Map<Int, Int>) = copy(done = done + (key to counts))

    /** The day, then a line for each reading, such as `morning=75:1,76:3`. */
    fun toText(): String = (
        listOf(day.toString()) + done.map { (key, counts) ->
            key + "=" + counts.entries.joinToString(",") { "${it.key}:${it.value}" }
        }
    ).joinToString("\n")

    companion object {
        /** Empty when [text] is from another day, or cannot be read. */
        fun fromText(text: String?, today: LocalDate): AdhkarProgress {
            val lines = text.orEmpty().lines()
            if (lines.first() != today.toString()) return AdhkarProgress(today)
            return AdhkarProgress(
                today,
                lines.drop(1).associate { line ->
                    line.substringBefore("=") to counts(line.substringAfter("=", ""))
                },
            )
        }

        private fun counts(text: String): Map<Int, Int> = text.split(",").mapNotNull { item ->
            val id = item.substringBefore(":").toIntOrNull()
            val count = item.substringAfter(":", "").toIntOrNull()
            if (id == null || count == null) null else id to count
        }.toMap()
    }
}
