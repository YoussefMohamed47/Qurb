package com.youssef.qurb.location

import org.junit.Assert.assertEquals
import org.junit.Test

class LocationCheckTest {
    private val cairo = GeoPoint(30.0444, 31.2357)
    private val near = GeoPoint(30.0454, 31.2357)
    private val far = GeoPoint(30.0624, 31.2357)

    @Test
    fun `the same place with the same name is unchanged`() =
        assertEquals(LocationCheck.UNCHANGED, locationCheckOf(cairo, near, "أ", "أ"))

    @Test
    fun `another name is an update, however near the place is`() =
        assertEquals(LocationCheck.UPDATED, locationCheckOf(cairo, near, "أ", "ب"))

    @Test
    fun `a move inside the same area is an update`() =
        assertEquals(LocationCheck.UPDATED, locationCheckOf(cairo, far, "أ", "أ"))

    @Test
    fun `a place without a name does not count as updated`() =
        assertEquals(LocationCheck.UNNAMED, locationCheckOf(cairo, far, "أ", null))
}
