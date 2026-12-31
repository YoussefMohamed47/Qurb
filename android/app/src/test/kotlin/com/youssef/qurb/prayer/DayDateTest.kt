package com.youssef.qurb.prayer

import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Test

class DayDateTest {
    private val date = LocalDate.of(2026, 12, 31)

    @Test
    fun `the date has its day, Gregorian and Hijri parts`() = assertEquals(
        mapOf(
            DatePart.DAY to "الخميس",
            DatePart.GREGORIAN to "٣١ ديسمبر ٢٠٢٦",
            DatePart.HIJRI to "٢٢ رجب ١٤٤٨",
        ),
        datePartsOf(date, 0),
    )

    @Test
    fun `the adjustment moves only the Hijri date`() {
        val adjusted = datePartsOf(date, -1)
        assertEquals("٢١ رجب ١٤٤٨", adjusted[DatePart.HIJRI])
        assertEquals("٣١ ديسمبر ٢٠٢٦", adjusted[DatePart.GREGORIAN])
    }

    @Test
    fun `the adjustment crosses the end of a Hijri month`() {
        // 1 Shaaban 1448 is 9 January 2027.
        val first = LocalDate.of(2027, 1, 9)
        assertEquals("١ شعبان ١٤٤٨", datePartsOf(first, 0)[DatePart.HIJRI])
        assertEquals("رجب", datePartsOf(first, -1)[DatePart.HIJRI]!!.split(" ")[1])
    }
}
