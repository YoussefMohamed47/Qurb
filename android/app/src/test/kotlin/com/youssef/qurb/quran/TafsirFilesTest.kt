package com.youssef.qurb.quran

import java.io.File
import java.security.MessageDigest
import org.junit.Assert.assertEquals
import org.junit.Assume.assumeTrue
import org.junit.Before
import org.junit.Test

/**
 * The files of the tafsir are what `tool/build_tafsir.py` wrote from the checked download. They are not in git, so
 * without them these tests are skipped. Never change a checksum to make a test pass.
 */
class TafsirFilesTest {
    // Unit tests run in android/app.
    private val folder = File("../../assets/tafsir")

    @Before
    fun `the files are here`() = assumeTrue(File(folder, "muyassar.json").exists())

    @Test
    fun `al-Muyassar is unchanged`() =
        assertEquals("23411aaea5ab88836303ef26b54fea9cb372ff49d91728c2e377c4418e31e2cd", sha256("muyassar.json"))

    @Test
    fun `the font of the quoted words is unchanged`() =
        assertEquals("d560bbbc7a90a4f4d416d206a5ac48bd8a1ad00273d64d232f16ca54941bd041", sha256("hafs.ttf"))

    private fun sha256(name: String) = MessageDigest.getInstance("SHA-256")
        .digest(File(folder, name).readBytes()).joinToString("") { "%02x".format(it) }
}
