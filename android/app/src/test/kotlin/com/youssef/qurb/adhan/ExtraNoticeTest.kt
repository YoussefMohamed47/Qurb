package com.youssef.qurb.adhan

import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.ExtraTimeAt
import java.time.Instant
import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ExtraNoticeTest {
    private val sunrise = ExtraTimeAt(ExtraTime.SUNRISE, Instant.parse("2026-12-31T04:50:00Z"))
    private val duha = ExtraTimeAt(ExtraTime.DUHA, Instant.parse("2026-12-31T05:15:00Z"))
    private val extras = listOf(sunrise, duha)

    private fun announced(
        now: Instant,
        last: Map<ExtraTime, Instant> = emptyMap(),
        off: Set<ExtraTime> = emptySet(),
    ) = extraToAnnounce(now, extras, { last[it] ?: Instant.EPOCH }, off)

    @Test
    fun `sunrise is announced at its time`() = assertEquals(sunrise, announced(sunrise.at))

    @Test
    fun `nothing is announced before sunrise`() = assertNull(announced(sunrise.at.minusMillis(1)))

    @Test
    fun `Duha is announced although sunrise was 25 minutes ago`() =
        assertEquals(duha, announced(duha.at, last = mapOf(ExtraTime.SUNRISE to sunrise.at)))

    @Test
    fun `Duha is not announced twice`() =
        assertNull(announced(duha.at.plusSeconds(60), last = mapOf(ExtraTime.DUHA to duha.at)))

    @Test
    fun `Duha is not announced at 5 minutes late`() = assertNull(announced(duha.at.plusSeconds(300)))

    @Test
    fun `one that is switched off is not announced`() =
        assertNull(announced(duha.at, off = setOf(ExtraTime.DUHA)))

    @Test
    fun `the phone wakes for the next one`() =
        assertEquals(duha.at, nextExtraNotice(sunrise.at, extras, emptySet()))

    @Test
    fun `the phone does not wake for one that is switched off`() =
        assertEquals(duha.at, nextExtraNotice(Instant.EPOCH, extras, setOf(ExtraTime.SUNRISE)))

    @Test
    fun `the phone does not wake again after Duha`() =
        assertNull(nextExtraNotice(duha.at, extras, emptySet()))

    @Test
    fun `two days in a row have different texts`() {
        val hadiths = listOf(Hadith("1", "", ""), Hadith("2", "", ""))
        val day = LocalDate.of(2026, 12, 31)
        assertNotEquals(hadithOf(day, hadiths), hadithOf(day.plusDays(1), hadiths))
    }

    @Test
    fun `without texts there is no hadith`() =
        assertNull(hadithOf(LocalDate.of(2026, 12, 31), emptyList()))
}
