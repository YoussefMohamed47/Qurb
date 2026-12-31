package com.youssef.qurb.widget

import com.youssef.qurb.prayer.ExtraTime
import org.junit.Assert.assertEquals
import org.junit.Test

class WidgetSettingsTest {
    private val default = WidgetSettings()
    private val custom = WidgetSettings(
        style = WidgetStyle.GLASS,
        font = WidgetFont.PLEX,
        fontPercent = 120,
        textColor = -16777216,
        backgroundColor = -5,
        transparency = 40,
        cornerRadius = 12,
        hidden = setOf(WidgetElement.AREA, WidgetElement.BARS),
        extraTimes = setOf(ExtraTime.DUHA),
    )

    @Test
    fun `saved settings are read back unchanged`() =
        assertEquals(custom, WidgetSettings.fromText(custom.toText(), default))

    @Test
    fun `the colour of the prayer is read back as no colour`() =
        assertEquals(default, WidgetSettings.fromText(default.toText(), default))

    @Test
    fun `a value that cannot be read becomes the default`() =
        assertEquals(default, WidgetSettings.fromText("style=NEON;fontPercent=big", default))

    @Test
    fun `a widget saved before sunrise and duha existed stays without them`() =
        assertEquals(
            emptySet<ExtraTime>(),
            WidgetSettings.fromText("style=SKY;hidden=AREA", default).extraTimes,
        )

    @Test
    fun `sizes stay inside their limits`() {
        val read = WidgetSettings.fromText("fontPercent=900;transparency=-3;cornerRadius=99", default)
        assertEquals(listOf(140, 0, 40), listOf(read.fontPercent, read.transparency, read.cornerRadius))
    }
}
