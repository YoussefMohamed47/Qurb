package com.youssef.qurb.adhkar

import com.youssef.qurb.prayer.arabicDigits
import com.youssef.qurb.quran.AYAH_DURATION
import com.youssef.qurb.quran.AYAH_END
import com.youssef.qurb.quran.AyahRef
import com.youssef.qurb.quran.lettersFor
import com.youssef.qurb.quran.lettersOf
import com.youssef.qurb.quran.turnOf
import java.time.Instant

/** The gradings of `hisn.json` that count as established. The others never leave the app's own screens. */
enum class Grading { SAHIHAYN, GRADED, DORAR }

/** A dhikr that is ready to show. [chapter] is the title of its chapter, which says when it is said. */
data class Dhikr(
    val id: Int,
    val chapterId: Int,
    val chapter: String,
    val text: String,
    val grading: Grading,
)

/** The ayat inside a dhikr. [words], counted from 1, is null when all of them are said. */
data class Quote(val surah: Int, val from: Int, val to: Int, val words: IntRange?)

/** An ayah between braces, or the mark of a footnote. */
private val SPECIAL = Regex("""\{[^{}]*\}|⟦\d+⟧""")

/**
 * The [text] of the book as it is, except that each quoted ayah comes from the Tanzil text in [ayat], and the
 * marks of the footnotes are left out. The same rule is in `adhkar_mapper.dart`. Fails when an ayah is missing:
 * nothing is guessed.
 */
fun shownText(text: String, quotes: List<Quote>, ayat: Map<AyahRef, String>): String {
    var used = 0
    val shown = SPECIAL.replace(text) {
        when {
            it.value.startsWith('⟦') -> ""
            // Braces without a reference only name a surah.
            quotes.isEmpty() -> it.value
            else -> quoted(quotes[used++], ayat)
        }
    }
    check(used == quotes.size) { "A Quran reference has no place in the text" }
    return shown
}

private fun quoted(quote: Quote, ayat: Map<AyahRef, String>): String {
    val shown = mutableListOf<String>()
    var place = 0
    for (number in quote.from..quote.to) {
        for (word in ayat.getValue(AyahRef(quote.surah, number)).split(' ')) {
            place++
            if (quote.words == null || place in quote.words) shown += word
        }
        if (quote.from != quote.to) shown += "$AYAH_END${arabicDigits(number)}"
    }
    return shown.joinToString(" ", prefix = "﴿", postfix = "﴾")
}

/** The source is in smaller letters than the text, so it takes about a third of the space. */
private const val SOURCE_SHARE = 3

/** The letters of the source line beside the title of the chapter. */
private const val SOURCE_LETTERS = 40

/** The adhkar that can be read in a widget of [width] by [height] dp. None is ever cut. */
fun adhkarFor(width: Float, height: Float, all: List<Dhikr>): List<Dhikr> {
    fun lettersWithSource(dhikr: Dhikr) =
        lettersOf(dhikr.text) + (lettersOf(dhikr.chapter) + SOURCE_LETTERS) / SOURCE_SHARE
    val limit = lettersFor(width, height)
    return all.filter { lettersWithSource(it) <= limit }
        // In a very small widget the shortest one is drawn smaller.
        .ifEmpty { listOf(all.minBy(::lettersWithSource)) }
}

/** The dhikr of the 5 minutes around [now], moved forward by one for each of [taps], as for an ayah. */
fun dhikrAt(now: Instant, adhkar: List<Dhikr>, taps: Int = 0): Dhikr =
    turnOf(Math.floorDiv(now.epochSecond, AYAH_DURATION.seconds) + taps, adhkar)
