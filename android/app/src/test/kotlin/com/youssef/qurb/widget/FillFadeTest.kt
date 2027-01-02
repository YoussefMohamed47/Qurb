package com.youssef.qurb.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class FillFadeTest {
    @Test
    fun `at the adhan the fill is clear where Samsung cuts it`() =
        assertEquals(FadeStop(0f, 0f), fillFade(100).first())

    @Test
    fun `in the last minutes the edge is already faint`() = assertTrue(fillFade(95).first().alpha < .3f)

    @Test
    fun `before that the edge has the full colour`() =
        assertEquals(listOf(FadeStop(.5f, 1f), FadeStop(1f, 0f)), fillFade(50))

    @Test
    fun `the right end is always clear`() =
        assertTrue((0..100).all { fillFade(it).last() == FadeStop(1f, 0f) })

    @Test
    fun `the edge gets fainter step by step, without a jump`() {
        val edges = (75..100).map { fillFade(it).first().alpha }
        assertTrue(edges.zipWithNext().all { (before, after) -> before - after in 0f..0.06f })
    }
}
