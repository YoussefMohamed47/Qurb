package com.youssef.qurb.location

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class AreaNameTest {
    @Test
    fun `the area comes before its city`() =
        assertEquals("المعادي، القاهرة", areaNameOf(null, "المعادي", null, "محافظة القاهرة"))

    @Test
    fun `the district is used when the locality is the city itself`() =
        assertEquals("المعادي، القاهرة", areaNameOf("المعادي", "القاهرة", null, "محافظة القاهرة"))

    @Test
    fun `the city is not written twice`() =
        assertEquals("القاهرة", areaNameOf(null, "القاهرة", null, "القاهرة"))

    @Test
    fun `the area stays alone when the city is not known`() =
        assertEquals("المعادي", areaNameOf(null, "المعادي", null, null))

    @Test
    fun `there is no name when nothing is known`() = assertNull(areaNameOf(null, "", null, null))
}
