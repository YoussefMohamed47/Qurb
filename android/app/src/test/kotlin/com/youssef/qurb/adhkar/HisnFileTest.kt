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
        assertEquals("2e27e8506f22422ff467d25ed69e2b660935853cc600ad692e74202dc5ee6839", sum)
    }
}
