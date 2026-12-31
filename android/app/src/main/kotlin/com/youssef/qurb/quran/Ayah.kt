package com.youssef.qurb.quran

import com.youssef.qurb.prayer.arabicDigits
import java.time.Duration
import java.time.Instant
import kotlin.random.Random

data class AyahRef(val surah: Int, val ayah: Int)

/** [text] is exactly the text of the Tanzil file, without the basmala that the file puts before a surah. */
data class Ayah(val ref: AyahRef, val surahName: String, val text: String)

/** Ayat that are shown together, because each one but the last is completed by the next. Mostly it is one ayah. */
data class Passage(val ayat: List<Ayah>) {
    /** The ayat as they are in the file. When there are several, each ends with its number. */
    val text: String
        get() = ayat.singleOrNull()?.text
            ?: ayat.joinToString(" ") { "${it.text} $AYAH_END${arabicDigits(it.ref.ayah)}" }
}

const val AYAH_END = '\u06DD'

/** The whole Quran as passages. [joined] are the ayat that do not end one. */
fun passagesOf(ayat: List<Ayah>, joined: Set<AyahRef>): List<Passage> {
    val passages = mutableListOf<MutableList<Ayah>>()
    for (ayah in ayat) {
        val previous = passages.lastOrNull()?.last()?.ref
        if (previous != null && previous in joined && previous.surah == ayah.ref.surah) {
            passages.last() += ayah
        } else {
            passages += mutableListOf(ayah)
        }
    }
    return passages.map(::Passage)
}

/**
 * Not shown in the widget: one sign in each is different in the text of the Madinah Mushaf, and it is not known
 * which is right. Found by `tool/check_quran.py` (ADR-0002).
 */
val AYAT_NOT_SHOWN: Set<AyahRef> = setOf(AyahRef(12, 11), AyahRef(17, 7), AyahRef(52, 37))

val AYAH_DURATION: Duration = Duration.ofMinutes(5)

// Any fixed number: the mixed order must stay the same after a restart.
private const val ORDER_SEED = 1

// Measured with Amiri Bold: a passage at this limit still gets letters of about 15 sp.
private const val AREA_PER_LETTER = 450f

/** The passages of the whole Quran that can be read in a widget of [width] by [height] dp. None is ever cut. */
fun passagesFor(width: Float, height: Float, all: List<Passage>): List<Passage> {
    val limit = lettersFor(width, height)
    return all.filter { passage ->
        passage.ayat.none { it.ref in AYAT_NOT_SHOWN } && passage.ayat.sumOf { lettersOf(it.text) } <= limit
    }
}

/** How many letters can be read in [width] by [height] dp. */
fun lettersFor(width: Float, height: Float): Float = width * height / AREA_PER_LETTER

fun lettersOf(text: String): Int = text.count { it.isLetter() && it != KASHIDA }

private const val KASHIDA = '\u0640'

/**
 * The passage of the 5 minutes around [now], moved forward by one for each of [taps]. The whole of [passages]
 * passes before one repeats. Nothing else decides it, so a late or lost refresh leaves no wrong state behind.
 */
fun passageAt(now: Instant, passages: List<Passage>, taps: Int = 0): Passage {
    val step = Math.floorDiv(now.epochSecond, AYAH_DURATION.seconds)
    return turnOf(step + taps, passages)
}

/** The one of [items] whose turn is at [step]. They come in a mixed order that never changes. */
fun <T> turnOf(step: Long, items: List<T>): T =
    items.shuffled(Random(ORDER_SEED))[Math.floorMod(step, items.size)]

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
