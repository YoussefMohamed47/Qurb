package com.youssef.qurb.quran

import java.io.File
import java.time.Instant
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AyahTest {
    // Unit tests run in android/app.
    private val folder = File("../../assets/quran")
    private val start = Instant.ofEpochSecond(1_800_000_000)
    private val marks = setOf("\u06D6", "\u06D7", "\u06D8", "\u06D9", "\u06DA", "\u06DB", "\u06DC", "\u06DD")

    private val all = readAyat(
        File(folder, "quran-uthmani.txt").inputStream(),
        File(folder, "quran-data.xml").inputStream(),
    )
    private val joined = readJoined(File(folder, "joined_ayat.txt").inputStream())
    private val passages = passagesOf(all, joined)
    private val at4x2 = passagesFor(350f, 176f, passages)
    private val at2x2 = passagesFor(166f, 166f, passages)

    private fun ayah(surah: Int, ayah: Int) = all.single { it.ref == AyahRef(surah, ayah) }

    @Test
    fun `the whole Quran is read`() = assertEquals(6236, all.map { it.ref }.toSet().size)

    @Test
    fun `an ayah is the unchanged end of its line in the file`() {
        val lines = File(folder, "quran-uthmani.txt").readLines()
        all.forEachIndexed { index, ayah ->
            val start = "${ayah.ref.surah}|${ayah.ref.ayah}|"
            assertTrue("${ayah.ref}", lines[index].startsWith(start) && lines[index].endsWith(ayah.text))
        }
    }

    @Test
    fun `only the basmala is removed, and only from the first ayah`() {
        val basmala = ayah(1, 1).text
        val lines = File(folder, "quran-uthmani.txt").readLines()
        val removed = all.mapIndexedNotNull { index, ayah ->
            lines[index].substringAfterLast('|').removeSuffix(ayah.text).trim()
                .takeIf { it.isNotEmpty() }?.let { ayah.ref to it }
        }
        assertEquals((2..114).filter { it != 9 }.map { AyahRef(it, 1) }, removed.map { it.first })
        // Surahs 95 and 97 write it with a shadda on its first letter.
        val withShadda = basmala.take(1) + "\u0651" + basmala.drop(1)
        assertEquals(setOf(basmala, withShadda), removed.map { it.second }.toSet())
    }

    @Test
    fun `an ayah gets the name of its own surah`() {
        val file = File(folder, "quran-data.xml").readText()
        val name = ayah(2, 152).surahName
        assertTrue(Regex("<sura index=\"2\" [^>]*name=\"$name\"").containsMatchIn(file))
    }

    @Test
    fun `the passages are the whole Quran in its order`() =
        assertEquals(all, passages.flatMap { it.ayat })

    @Test
    fun `no passage crosses to another surah`() =
        assertTrue(passages.all { passage -> passage.ayat.map { it.ref.surah }.distinct().size == 1 })

    @Test
    fun `an ayah that the next one completes is shown with it`() {
        val passage = passages.single { it.ayat.first().ref == AyahRef(107, 4) }
        assertEquals(listOf(4, 5, 6, 7), passage.ayat.map { it.ref.ayah })
    }

    @Test
    fun `an ayah alone has no number in its text`() {
        val alone = passages.first { it.ayat.size == 1 }
        assertEquals(alone.ayat.single().text, alone.text)
    }

    @Test
    fun `ayat together keep their text, each with its number`() {
        val first = ayah(107, 4)
        val second = ayah(107, 5)
        assertEquals(
            "${first.text} \u06DD٤ ${second.text} \u06DD٥",
            Passage(listOf(first, second)).text,
        )
    }

    @Test
    fun `a widget of 4x2 has most of the Quran`() = assertTrue(at4x2.sumOf { it.ayat.size } > 5700)

    @Test
    fun `a small widget has only shorter passages`() = assertTrue(
        at2x2.size in 3000..<at4x2.size && at4x2.none { AyahRef(2, 282) in it.ayat.map(Ayah::ref) },
    )

    @Test
    fun `a large widget has every passage that is confirmed`() = assertEquals(
        passages.filter { it.ayat.none { ayah -> ayah.ref in AYAT_NOT_SHOWN } },
        passagesFor(900f, 900f, passages),
    )

    @Test
    fun `the ayah stays for 5 minutes`() =
        assertEquals(passageAt(start, at4x2), passageAt(start.plusSeconds(299), at4x2))

    @Test
    fun `the ayah changes after 5 minutes`() =
        assertNotEquals(passageAt(start, at4x2), passageAt(start.plusSeconds(300), at4x2))

    @Test
    fun `a tap brings the ayah that was next`() = assertEquals(
        passageAt(start.plusSeconds(300), at4x2),
        passageAt(start, at4x2, taps = 1),
    )

    @Test
    fun `after a tap the ayah still changes with the time`() = assertNotEquals(
        passageAt(start, at4x2, taps = 1),
        passageAt(start.plusSeconds(300), at4x2, taps = 1),
    )

    @Test
    fun `a round shows every ayah once`() {
        val some = passages.take(200)
        val round = some.indices.map { passageAt(start.plusSeconds(300L * it), some) }
        assertEquals(some.toSet(), round.toSet())
    }

    @Test
    fun `lines keep the text unchanged`() {
        for (passage in passages) {
            assertEquals(passage.text, linesOf(passage.text) { it.length <= 30 }.joinToString(" "))
        }
    }

    @Test
    fun `no line starts with a pause mark or the number of an ayah`() {
        for (passage in passages) {
            val lines = linesOf(passage.text) { it.length <= 30 }
            assertTrue("${passage.ayat.first().ref}", lines.none { it.take(1) in marks })
        }
    }

    @Test
    fun `a sign before the first word stays with it`() {
        // 15:49 starts with the rub-el-hizb sign.
        val text = ayah(15, 49).text
        assertTrue(linesOf(text) { false }.first().length > 1)
    }
}
