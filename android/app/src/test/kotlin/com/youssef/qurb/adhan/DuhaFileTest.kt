package com.youssef.qurb.adhan

import java.io.File
import java.security.MessageDigest
import org.junit.Assert.assertEquals
import org.junit.Test

class DuhaFileTest {
    /** Change the checksum only together with `tool/build_duha.py`, never after an edit by hand. */
    @Test
    fun `the Duha texts are unchanged`() {
        // Unit tests run in android/app.
        val file = File("../../assets/hadith/duha.json")
        val sum = MessageDigest.getInstance("SHA-256").digest(file.readBytes())
            .joinToString("") { "%02x".format(it) }
        assertEquals("32514665f598354ea8090b18eebccea1c6b79e04843a4b468b3494d5a24ed5c8", sum)
    }
}
