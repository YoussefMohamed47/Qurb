package com.youssef.qurb.widget

import android.util.SizeF

/** [defaultSize], in dp, is used when the host does not report a size. */
enum class WidgetKind(
    val provider: Class<out PrayerWidgetProvider>,
    val defaultSize: SizeF,
    val elements: List<WidgetElement>,
    val defaults: WidgetSettings,
) {
    FULL(
        PrayerWidget::class.java,
        SizeF(350f, 176f),
        listOf(
            WidgetElement.NAME,
            WidgetElement.COUNTDOWN,
            WidgetElement.AREA,
            WidgetElement.PRAYERS,
            WidgetElement.BARS,
            WidgetElement.DAY,
            WidgetElement.GREGORIAN,
            WidgetElement.HIJRI,
        ),
        WidgetSettings(),
    ),
    RING(
        RingWidget::class.java,
        SizeF(166f, 166f),
        listOf(WidgetElement.NAME, WidgetElement.COUNTDOWN, WidgetElement.TIME),
        WidgetSettings(),
    ),
    PILL(
        PillWidget::class.java,
        SizeF(350f, 74f),
        listOf(WidgetElement.NAME, WidgetElement.COUNTDOWN, WidgetElement.TIME),
        WidgetSettings(cornerRadius = 40),
    ),
    LIST(
        ListWidget::class.java,
        SizeF(166f, 250f),
        emptyList(),
        WidgetSettings(style = WidgetStyle.GLASS, transparency = 66),
    ),

    /** Nothing can be hidden: the source of an ayah always shows. Its font is always Amiri. */
    AYAH(
        AyahWidget::class.java,
        SizeF(350f, 176f),
        emptyList(),
        WidgetSettings(),
    ),

    /** As for [AYAH]: its source and its grading always show. */
    DHIKR(
        DhikrWidget::class.java,
        SizeF(350f, 176f),
        emptyList(),
        WidgetSettings(),
    ),
    ;

    /** An ayah or a dhikr. It needs no place, and a tap brings the next one. */
    val isText: Boolean get() = this == AYAH || this == DHIKR
}
