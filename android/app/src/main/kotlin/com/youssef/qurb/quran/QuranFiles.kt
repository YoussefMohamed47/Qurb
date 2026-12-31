package com.youssef.qurb.quran

import java.io.InputStream
import javax.xml.parsers.DocumentBuilderFactory
import org.w3c.dom.Element

/** Reads [refs] from the two Tanzil files. Fails if one is missing: nothing is guessed. */
fun readAyat(text: InputStream, data: InputStream, refs: List<AyahRef>): Map<AyahRef, Ayah> {
    val names = surahNames(data)
    val wanted = refs.associateBy { "${it.surah}|${it.ayah}|" }
    val texts = text.bufferedReader().useLines { lines ->
        lines.mapNotNull { line ->
            // A line is "surah|ayah|text".
            val start = line.indexOf('|', line.indexOf('|') + 1) + 1
            wanted[line.take(start)]?.let { it to line.substring(start) }
        }.toMap()
    }
    return refs.associateWith { Ayah(it, names.getValue(it.surah), texts.getValue(it)) }
}

private fun surahNames(data: InputStream): Map<Int, String> {
    val surahs = data.use { DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(it) }
        .getElementsByTagName("sura")
    return (0 until surahs.length).map { surahs.item(it) as Element }
        .associate { it.getAttribute("index").toInt() to it.getAttribute("name") }
}
