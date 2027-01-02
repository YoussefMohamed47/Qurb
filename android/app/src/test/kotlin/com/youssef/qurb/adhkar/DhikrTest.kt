package com.youssef.qurb.adhkar

import com.youssef.qurb.TestJson
import com.youssef.qurb.quran.AyahRef
import com.youssef.qurb.quran.lettersOf
import com.youssef.qurb.quran.readAyat
import java.io.File
import java.time.Instant
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

class DhikrTest {
    // Unit tests run in android/app.
    private val folder = File("../../assets")
    private val now = Instant.ofEpochSecond(1_800_000_000)
    private val ayat = readAyat(
        File(folder, "quran/quran-uthmani.txt").inputStream(),
        File(folder, "quran/quran-data.xml").inputStream(),
    ).associate { it.ref to it.text }

    private val open = (TestJson.read(File(folder, "adhkar/reviewed.json").readText()) as List<*>).toSet()
    private val book = (TestJson.read(File(folder, "adhkar/hisn.json").readText()) as Map<*, *>).items("chapters")

    /** The same as `DhikrStore.read`, which needs Android's JSON reader. */
    private val all: List<Dhikr> = book.filter { it["id"] in open }.flatMap { chapter ->
        chapter.items("adhkar").filter { it["grading"] in setOf("sahihayn", "graded", "dorar") }.map {
            Dhikr(
                it["id"] as Int,
                chapter["id"] as Int,
                chapter["title"] as String,
                shownText(it["text"] as String, quotesOf(it), ayat),
                Grading.valueOf((it["grading"] as String).uppercase()),
            )
        }
    }

    @Suppress("UNCHECKED_CAST")
    private fun Map<*, *>.items(name: String) = (this[name] as List<Map<*, *>>?).orEmpty()

    private fun quotesOf(dhikr: Map<*, *>) = dhikr.items("quran").map { quote ->
        val words = quote["words"] as List<*>?
        Quote(
            quote["surah"] as Int,
            quote["from"] as Int,
            quote["to"] as Int,
            words?.let { it[0] as Int..it[1] as Int },
        )
    }

    private fun dhikr(id: Int) = all.single { it.id == id }

    @Test
    fun `every established dhikr of the open chapters is there`() = assertEquals(248, all.size)

    @Test
    fun `a dhikr that was not confirmed stays out`() =
        assertTrue(all.none { it.id in setOf(20, 21, 98, 166) })

    @Test
    fun `no mark of a footnote is left`() = assertTrue(all.none { '⟦' in it.text || '⟧' in it.text })

    @Test
    fun `a dhikr without an ayah keeps the text of the book`() {
        val texts = book.flatMap { it.items("adhkar") }.associate { it["id"] to it["text"] as String }
        for (dhikr in all.filter { '﴿' !in it.text }) {
            assertEquals(Regex("⟦\\d+⟧").replace(texts.getValue(dhikr.id), ""), dhikr.text)
        }
    }

    @Test
    fun `an ayah comes from the Tanzil text`() =
        assertEquals("﴿${ayat[AyahRef(2, 255)]}﴾", dhikr(100).text.substringBefore('﴾') + "﴾")

    @Test
    fun `several ayat have their numbers`() {
        val text = dhikr(101).text
        assertTrue("${ayat[AyahRef(2, 285)]} \u06DD٢٨٥ ${ayat[AyahRef(2, 286)]} \u06DD٢٨٦" in text)
    }

    @Test
    fun `a part of an ayah is only that part`() {
        // 235 says 2:201 without its first three words.
        val words = ayat.getValue(AyahRef(2, 201)).split(' ')
        assertTrue("﴿${words.subList(3, 14).joinToString(" ")}﴾" in dhikr(235).text)
    }

    @Test
    fun `a missing ayah is an error, not a gap`() {
        assertThrows(NoSuchElementException::class.java) {
            shownText("{ }", listOf(Quote(1, 1, 1, null)), emptyMap())
        }
    }

    @Test
    fun `an ayah without a place is an error`() {
        assertThrows(IllegalStateException::class.java) {
            shownText("", listOf(Quote(1, 1, 1, null)), ayat)
        }
    }

    @Test
    fun `a small widget has only short ones`() {
        val small = adhkarFor(166f, 166f, all)
        assertTrue(small.size in 40..80 && small.all { lettersOf(it.text) <= 61 })
    }

    @Test
    fun `a widget too small for any shows the shortest`() =
        assertEquals(1, adhkarFor(20f, 20f, all).size)

    @Test
    fun `a tap brings the next one`() = assertEquals(
        dhikrAt(now.plusSeconds(300), all),
        dhikrAt(now, all, taps = 1),
    )

    @Test
    fun `the dhikr changes after 5 minutes`() =
        assertNotEquals(dhikrAt(now, all), dhikrAt(now.plusSeconds(300), all))

    @Test
    fun `an hour never gets one that is too long for the notification`() {
        val shown = (0L until all.size).mapNotNull { dhikrOfHour(now.plusSeconds(it * 3600), all) }.toSet()
        assertEquals(all.filter { lettersOf(it.text) <= 300 }.toSet(), shown)
    }
}
