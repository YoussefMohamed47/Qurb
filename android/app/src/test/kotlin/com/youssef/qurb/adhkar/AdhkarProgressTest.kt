package com.youssef.qurb.adhkar

import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Test

class AdhkarProgressTest {
    private val today = LocalDate.of(2026, 12, 31)
    private val progress = AdhkarProgress(today)
        .with("morning", mapOf(75 to 1, 76 to 3))
        .with("28", mapOf(99 to 2))

    @Test
    fun `saved progress is read back unchanged`() =
        assertEquals(progress, AdhkarProgress.fromText(progress.toText(), today))

    @Test
    fun `a reading that was started again is read back empty`() {
        val restarted = progress.with("28", emptyMap())
        assertEquals(restarted, AdhkarProgress.fromText(restarted.toText(), today))
    }

    @Test
    fun `progress starts again the next day`() {
        val tomorrow = today.plusDays(1)
        assertEquals(AdhkarProgress(tomorrow), AdhkarProgress.fromText(progress.toText(), tomorrow))
    }

    @Test
    fun `nothing saved is no progress`() =
        assertEquals(AdhkarProgress(today), AdhkarProgress.fromText(null, today))

    @Test
    fun `a count that cannot be read is left out`() = assertEquals(
        mapOf("28" to mapOf(99 to 2)),
        AdhkarProgress.fromText("2026-12-31\n28=99:2,x:1,100", today).done,
    )
}
