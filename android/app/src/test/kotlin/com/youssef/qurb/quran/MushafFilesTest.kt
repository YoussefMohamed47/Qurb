package com.youssef.qurb.quran

import java.io.File
import java.security.MessageDigest
import org.junit.Assert.assertEquals
import org.junit.Assume.assumeTrue
import org.junit.Before
import org.junit.Test

/**
 * The files of the Mushaf page are what `tool/build_mushaf.py` wrote from the checked downloads. They are not
 * in git, so without them these tests are skipped. Never change a checksum to make a test pass.
 */
class MushafFilesTest {
    // Unit tests run in android/app.
    private val folder = File("../../assets/mushaf")
    private val pages = File(folder, "pages.json")

    @Before
    fun `the files are here`() = assumeTrue(pages.exists())

    @Test
    fun `the pages are unchanged`() =
        assertEquals("7168169027a89d4ec1dcb8feaa21c94e7722db7378cbe85d8957a2a1697a90c4", sha256(listOf(pages)))

    @Test
    fun `the fonts of all pages are unchanged`() = assertEquals(
        "146581b3cc726bb228ece2d915b5c8c14c842b4fe0b77ceabfaa541ccf37efd8",
        sha256((1..604).map { File(folder, "p$it.ttf") }),
    )

    private fun sha256(files: List<File>): String {
        val digest = MessageDigest.getInstance("SHA-256")
        files.forEach { digest.update(it.readBytes()) }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }
}
