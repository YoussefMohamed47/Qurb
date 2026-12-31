package com.youssef.qurb.quran

import java.io.File
import java.security.MessageDigest
import javax.xml.parsers.DocumentBuilderFactory
import org.junit.Assert.assertEquals
import org.junit.Test
import org.w3c.dom.Element

/**
 * The files are exactly what Tanzil published. If a checksum fails, put the original file back. Change a
 * checksum only for a new Tanzil release.
 */
class QuranFilesTest {
    // Unit tests run in android/app.
    private val folder = File("../../assets/quran")
    private val text = File(folder, "quran-uthmani.txt")
    private val data = File(folder, "quran-data.xml")

    @Test
    fun `the Quran text is unchanged`() =
        assertEquals("7f30c647331a61100ebf24a80507dc0fcdd9f2df97f1312b5b2dfcb982a7f326", sha256(text))

    @Test
    fun `the surah names are unchanged`() =
        assertEquals("8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a", sha256(data))

    @Test
    fun `every surah has the number of ayat its data says`() {
        val inText = text.readLines()
            .filter { it.isNotEmpty() && !it.startsWith("#") }
            .groupingBy { it.substringBefore('|').toInt() }
            .eachCount()
        val suras = DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(data)
            .getElementsByTagName("sura")
        val inData = (0 until suras.length).map { suras.item(it) as Element }
            .associate { it.getAttribute("index").toInt() to it.getAttribute("ayas").toInt() }
        assertEquals(114, inData.size)
        assertEquals(inData, inText)
    }

    private fun sha256(file: File): String = MessageDigest.getInstance("SHA-256")
        .digest(file.readBytes())
        .joinToString("") { "%02x".format(it) }
}
