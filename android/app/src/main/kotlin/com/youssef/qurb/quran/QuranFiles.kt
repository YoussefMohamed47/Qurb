package com.youssef.qurb.quran

import java.io.InputStream
import javax.xml.parsers.DocumentBuilderFactory
import org.w3c.dom.Element

/** Reads the whole Quran from the two Tanzil files. Fails if a surah has no name: nothing is guessed. */
fun readAyat(text: InputStream, data: InputStream): List<Ayah> {
    val names = surahNames(data)
    return text.bufferedReader().useLines { lines ->
        // A line is "surah|ayah|text". The copyright notice at the end has other lines.
        lines.map { it.split('|') }.filter { it.size == 3 }.map { (surah, ayah, line) ->
            val ref = AyahRef(surah.toInt(), ayah.toInt())
            Ayah(ref, names.getValue(ref.surah), withoutBasmala(ref, line))
        }.toList()
    }
}

/** Reads the ayat that are completed by the next one. A line is "surah|ayah", and "#" starts a comment. */
fun readJoined(file: InputStream): Set<AyahRef> = file.bufferedReader().useLines { lines ->
    lines.filterNot { it.startsWith('#') }.map { it.split('|') }
        .map { (surah, ayah) -> AyahRef(surah.toInt(), ayah.toInt()) }.toSet()
}

/** The file puts the basmala before the first ayah of a surah. In surah 1 it is the ayah, and surah 9 has none. */
private fun withoutBasmala(ref: AyahRef, line: String): String =
    if (ref.ayah != 1 || ref.surah == 1 || ref.surah == 9) {
        line
    } else {
        line.split(' ', limit = BASMALA_WORDS + 1).last()
    }

private const val BASMALA_WORDS = 4

private fun surahNames(data: InputStream): Map<Int, String> {
    val surahs = data.use { DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(it) }
        .getElementsByTagName("sura")
    return (0 until surahs.length).map { surahs.item(it) as Element }
        .associate { it.getAttribute("index").toInt() to it.getAttribute("name") }
}
