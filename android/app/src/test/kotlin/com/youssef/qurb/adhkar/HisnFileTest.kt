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
        assertEquals("f76f4c1335fa5f27a40fe9bf683d70e9a51c2f2aef4c2f33ce6481491ab7771f", sum)
    }
}
