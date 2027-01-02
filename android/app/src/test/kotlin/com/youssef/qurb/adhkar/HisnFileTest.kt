package com.youssef.qurb.adhkar

import java.io.File
import java.security.MessageDigest
import org.junit.Assert.assertEquals
import org.junit.Test

class HisnFileTest {
    /** Change the checksum only together with `tool/build_hisn.py`, never after an edit by hand. */
    @Test
    fun `the adhkar file is unchanged`() {
        // Unit tests run in android/app.
        val file = File("../../assets/adhkar/hisn.json")
        val sum = MessageDigest.getInstance("SHA-256").digest(file.readBytes())
            .joinToString("") { "%02x".format(it) }
        assertEquals("6b525a3ae90c3a26e22b1343410a545b235bbeafb2995f79987306384a1d303d", sum)
    }
}
