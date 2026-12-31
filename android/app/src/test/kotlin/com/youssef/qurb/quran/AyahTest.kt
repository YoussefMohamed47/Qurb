package com.youssef.qurb.quran

import java.io.File
import java.time.Instant
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

class AyahTest {
    // Unit tests run in android/app.
    private val folder = File("../../assets/quran")
    private val start = Instant.ofEpochSecond(1_800_000_000)
    private val marks = setOf("\u06DA", "\u06D6", "\u06D7", "\u06DE")

    private fun read(refs: List<AyahRef>) = readAyat(
        File(folder, "quran-uthmani.txt").inputStream(),
        File(folder, "quran-data.xml").inputStream(),
        refs,
    )

    @Test
    fun `every ayah of the list is the unchanged line of the file`() {
        val lines = File(folder, "quran-uthmani.txt").readLines().toSet()
        for (ayah in read(ALL_AYAT).values) {
            assertTrue("${ayah.ref}", "${ayah.ref.surah}|${ayah.ref.ayah}|${ayah.text}" in lines)
        }
    }

    @Test
    fun `an ayah gets the name of its own surah`() {
        val file = File(folder, "quran-data.xml").readText()
        val ayah = read(listOf(AyahRef(2, 152))).values.single()
        assertTrue(Regex("<sura index=\"2\" [^>]*name=\"${ayah.surahName}\"").containsMatchIn(file))
    }

    @Test
    fun `an ayah that is not in the file fails`() {
        assertThrows(NoSuchElementException::class.java) { read(listOf(AyahRef(2, 999))) }
    }

    @Test
    fun `the list has no first ayah, which carries the basmala`() =
        assertTrue(ALL_AYAT.none { it.ayah == 1 })

    @Test
    fun `the list has no ayah twice`() = assertEquals(ALL_AYAT.size, ALL_AYAT.toSet().size)

    @Test
    fun `the ayah stays for 5 minutes`() =
        assertEquals(ayahAt(start, ALL_AYAT), ayahAt(start.plusSeconds(299), ALL_AYAT))

    @Test
    fun `the ayah changes after 5 minutes`() =
        assertNotEquals(ayahAt(start, ALL_AYAT), ayahAt(start.plusSeconds(300), ALL_AYAT))

    @Test
    fun `a tap brings the ayah that was next`() = assertEquals(
        ayahAt(start.plusSeconds(300), ALL_AYAT),
        ayahAt(start, ALL_AYAT, taps = 1),
    )

    @Test
    fun `after a tap the ayah still changes with the time`() = assertNotEquals(
        ayahAt(start, ALL_AYAT, taps = 1),
        ayahAt(start.plusSeconds(300), ALL_AYAT, taps = 1),
    )

    @Test
    fun `a round shows every ayah once`() {
        val round = ALL_AYAT.indices.map { ayahAt(start.plusSeconds(300L * it), ALL_AYAT) }
        assertEquals(ALL_AYAT.toSet(), round.toSet())
    }

    @Test
    fun `lines keep the text unchanged`() {
        for (ayah in read(ALL_AYAT).values) {
            assertEquals(ayah.text, linesOf(ayah.text) { it.length <= 30 }.joinToString(" "))
        }
    }

    @Test
    fun `no line starts with a pause mark`() {
        for (ayah in read(ALL_AYAT).values) {
            val lines = linesOf(ayah.text) { it.length <= 30 }
            assertTrue("${ayah.ref}", lines.none { it.take(1) in marks })
        }
    }

    @Test
    fun `a sign before the first word stays with it`() {
        // 15:49 starts with the rub-el-hizb sign.
        val text = read(listOf(AyahRef(15, 49))).values.single().text
        assertTrue(linesOf(text) { false }.first().length > 1)
    }
}
