package com.youssef.qurb.quran

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ReadingPlaceTest {
    @Test
    fun `a saved place is read back unchanged`() {
        val place = ReadingPlace(Riwayah.HAFS, AyahRef(2, 255))
        assertEquals(place, ReadingPlace.fromText(place.toText()))
    }

    @Test
    fun `nothing saved is no place`() = assertNull(ReadingPlace.fromText(null))

    @Test
    fun `a place that cannot be read is no place`() = assertNull(ReadingPlace.fromText("HAFS|2|x"))

    @Test
    fun `a riwayah that the app does not know is no place`() = assertNull(ReadingPlace.fromText("OTHER|2|255"))
}
