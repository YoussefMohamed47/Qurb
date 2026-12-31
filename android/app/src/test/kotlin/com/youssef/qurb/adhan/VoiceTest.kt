package com.youssef.qurb.adhan

import com.youssef.qurb.prayer.Prayer
import kotlin.random.Random
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class VoiceTest {
    private val all = Voice.entries

    private fun pick(prayer: Prayer, choice: Voice?, available: List<Voice> = all, seed: Int = 1) =
        voiceFor(prayer, choice, available, Random(seed))

    @Test
    fun `the chosen voice is used`() {
        assertEquals(Voice.REFAAT, pick(Prayer.ASR, Voice.REFAAT))
    }

    @Test
    fun `random at Fajr picks only a Fajr recording`() {
        assertTrue((1..200).all { pick(Prayer.FAJR, null, seed = it)!!.isFajr })
    }

    @Test
    fun `random at the other prayers never picks a Fajr recording`() {
        assertTrue((1..200).none { pick(Prayer.MAGHRIB, null, seed = it)!!.isFajr })
    }

    @Test
    fun `random reaches every voice`() {
        val picked = (1..500).map { pick(Prayer.ISHA, null, seed = it) }.toSet()
        assertEquals(all.filterNot { it.isFajr }.toSet(), picked)
    }

    @Test
    fun `a normal voice chosen for Fajr is not used`() {
        assertTrue(pick(Prayer.FAJR, Voice.REFAAT)!!.isFajr)
    }

    @Test
    fun `without a Fajr recording Fajr has no voice`() {
        assertNull(pick(Prayer.FAJR, Voice.FAJR_MAKKAH, all.filterNot { it.isFajr }))
    }

    @Test
    fun `a chosen voice that the app does not have is replaced`() {
        assertEquals(Voice.HUSARY, pick(Prayer.DHUHR, Voice.REFAAT, listOf(Voice.HUSARY)))
    }
}
