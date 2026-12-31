package com.youssef.qurb.widget

import com.youssef.qurb.prayer.ExtraTime

enum class WidgetStyle { SKY, GLASS, COLOR, TEXT }

enum class WidgetFont { AMIRI, PLEX }

/** A part of a widget that the user can hide. */
enum class WidgetElement {
    NAME, COUNTDOWN, AREA, TIME, PRAYERS, BARS, DAY, GREGORIAN, HIJRI;

    companion object {
        val DATE = setOf(DAY, GREGORIAN, HIJRI)
    }
}

/**
 * How one placed widget looks. [backgroundColor] is null for the colour of the prayer on screen.
 * [transparency] belongs to the background only, never to the text.
 */
data class WidgetSettings(
    val style: WidgetStyle = WidgetStyle.SKY,
    val font: WidgetFont = WidgetFont.AMIRI,
    val fontPercent: Int = 100,
    val textColor: Int = WHITE,
    val backgroundColor: Int? = null,
    val transparency: Int = 0,
    val cornerRadius: Int = 28,
    val hidden: Set<WidgetElement> = emptySet(),
    /** Sunrise and Duha are chosen, not hidden, so a widget saved before they existed stays without them. */
    val extraTimes: Set<ExtraTime> = emptySet(),
) {
    /** Used for storage and for the Flutter channel. */
    fun toMap(): Map<String, String> = mapOf(
        STYLE to style.name,
        FONT to font.name,
        FONT_PERCENT to fontPercent.toString(),
        TEXT_COLOR to textColor.toString(),
        BACKGROUND_COLOR to backgroundColor?.toString().orEmpty(),
        TRANSPARENCY to transparency.toString(),
        CORNER_RADIUS to cornerRadius.toString(),
        HIDDEN to hidden.joinToString(",") { it.name },
        EXTRA_TIMES to extraTimes.joinToString(",") { it.name },
    )

    fun toText(): String = toMap().entries.joinToString(";") { "${it.key}=${it.value}" }

    companion object {
        const val WHITE = -1
        private const val STYLE = "style"
        private const val FONT = "font"
        private const val FONT_PERCENT = "fontPercent"
        private const val TEXT_COLOR = "textColor"
        private const val BACKGROUND_COLOR = "backgroundColor"
        private const val TRANSPARENCY = "transparency"
        private const val CORNER_RADIUS = "cornerRadius"
        private const val HIDDEN = "hidden"
        private const val EXTRA_TIMES = "extraTimes"

        /** A missing or unreadable value falls back to the one in [default]. */
        fun fromMap(map: Map<String, String>, default: WidgetSettings): WidgetSettings {
            fun number(key: String, range: IntRange, fallback: Int) =
                map[key]?.toIntOrNull()?.coerceIn(range) ?: fallback
            return WidgetSettings(
                style = WidgetStyle.entries.find { it.name == map[STYLE] } ?: default.style,
                font = WidgetFont.entries.find { it.name == map[FONT] } ?: default.font,
                fontPercent = number(FONT_PERCENT, 60..140, default.fontPercent),
                textColor = map[TEXT_COLOR]?.toIntOrNull() ?: default.textColor,
                backgroundColor = map[BACKGROUND_COLOR]
                    ?.let { it.toIntOrNull() } ?: default.backgroundColor,
                transparency = number(TRANSPARENCY, 0..100, default.transparency),
                cornerRadius = number(CORNER_RADIUS, 0..40, default.cornerRadius),
                hidden = map[HIDDEN]?.split(",")
                    ?.mapNotNull { name -> WidgetElement.entries.find { it.name == name } }?.toSet()
                    ?: default.hidden,
                extraTimes = map[EXTRA_TIMES]?.split(",")
                    ?.mapNotNull { name -> ExtraTime.entries.find { it.name == name } }?.toSet()
                    ?: default.extraTimes,
            )
        }

        fun fromText(text: String, default: WidgetSettings): WidgetSettings = fromMap(
            text.split(";").associate { it.substringBefore("=") to it.substringAfter("=", "") },
            default,
        )
    }
}
