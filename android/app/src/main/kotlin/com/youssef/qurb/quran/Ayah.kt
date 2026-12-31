package com.youssef.qurb.quran

import java.time.Duration
import java.time.Instant
import kotlin.random.Random

data class AyahRef(val surah: Int, val ayah: Int)

/** [text] is exactly the text of the Tanzil file. */
data class Ayah(val ref: AyahRef, val surahName: String, val text: String)

val AYAH_DURATION: Duration = Duration.ofMinutes(5)

// Any fixed number: the mixed order must stay the same after a restart.
private const val ORDER_SEED = 1

/**
 * The ayah of the 5 minutes around [now], moved forward by one for each of [taps]. The whole of [refs]
 * passes before one repeats. Nothing else decides it, so a late or lost refresh leaves no wrong state behind.
 */
fun ayahAt(now: Instant, refs: List<AyahRef>, taps: Int = 0): AyahRef {
    val step = Math.floorDiv(now.epochSecond, AYAH_DURATION.seconds)
    return refs.shuffled(Random(ORDER_SEED))[Math.floorMod(step + taps, refs.size)]
}

/**
 * Splits [text] into lines that pass [fits]. A mark that stands alone, such as a pause mark, stays on the
 * line of its word. The lines joined with a space are [text] again. A single word is never split.
 */
fun linesOf(text: String, fits: (String) -> Boolean): List<String> {
    val words = mutableListOf<String>()
    for (part in text.split(' ')) {
        val previous = words.lastOrNull()
        val belongsToPrevious = previous != null &&
            (part.none(Char::isLetter) || previous.none(Char::isLetter))
        if (belongsToPrevious) words[words.lastIndex] = "$previous $part" else words += part
    }
    val lines = mutableListOf<String>()
    for (word in words) {
        val longer = lines.lastOrNull()?.let { "$it $word" }
        if (longer != null && fits(longer)) lines[lines.lastIndex] = longer else lines += word
    }
    return lines
}
