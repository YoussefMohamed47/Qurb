package com.youssef.qurb.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AyahScaleTest {
    @Test
    fun `a widget of 4x2 or smaller keeps the normal size`() =
        assertEquals(listOf(1f, 1f), listOf(ayahScale(350f, 176f), ayahScale(166f, 166f)))

    @Test
    fun `a taller widget gets larger text`() = assertTrue(ayahScale(350f, 360f) > 1.3f)

    @Test
    fun `the text stops at twice its size`() = assertEquals(2f, ayahScale(900f, 1200f))
}
