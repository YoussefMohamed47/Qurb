package com.youssef.qurb.location

import java.time.Duration
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class GeoPointTest {
    private val cairo = GeoPoint(30.0444, 31.2357)

    @Test
    fun `the distance from Cairo to Alexandria is about 180 km`() {
        assertEquals(180.0, cairo.distanceKmTo(GeoPoint(31.2001, 29.9187)), 5.0)
    }

    @Test
    fun `the first location always counts`() = assertTrue(isMeaningfulMove(null, cairo))

    @Test
    fun `a move of about 500 m is ignored`() =
        assertFalse(isMeaningfulMove(cairo, GeoPoint(30.0489, 31.2357)))

    @Test
    fun `the newest known place is used`() {
        val giza = GeoPoint(29.9870, 31.2118)
        val fixes = listOf(Fix(giza, Duration.ofMinutes(20)), Fix(cairo, Duration.ofMinutes(2)))
        assertEquals(cairo, newestFix(fixes, Duration.ofMinutes(30)))
    }

    @Test
    fun `a known place that is too old is not used`() =
        assertNull(newestFix(listOf(Fix(cairo, Duration.ofMinutes(31))), Duration.ofMinutes(30)))

    @Test
    fun `a move of about 2 km counts, because the area may have another name`() =
        assertTrue(isMeaningfulMove(cairo, GeoPoint(30.0624, 31.2357)))
}
