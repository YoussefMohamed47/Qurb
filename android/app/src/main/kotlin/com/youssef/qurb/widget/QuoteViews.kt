package com.youssef.qurb.widget

import android.content.Context
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import androidx.annotation.StringRes
import com.youssef.qurb.R
import com.youssef.qurb.prayer.Prayer
import kotlin.math.sqrt

/** A text that is never shown without its [source]. */
data class SourcedText(val text: String, val source: String)

/** Draws the ayah and the dhikr widgets. [prayer] gives the colour. It is null while the place is unknown. */
class QuoteViews(private val context: Context, private val prayer: Prayer?) {
    private val art = PrayerArt(context)

    /** Without a [quote] it shows [unreadable]. */
    fun of(
        kind: WidgetKind,
        size: SizeF,
        settings: WidgetSettings,
        quote: SourcedText?,
        @StringRes unreadable: Int,
    ): RemoteViews = RemoteViews(context.packageName, R.layout.widget_ayah).apply {
        // Without a place the sky is unknown, so one fixed colour takes its place.
        val look = if (prayer == null && settings.style == WidgetStyle.SKY) {
            settings.copy(style = WidgetStyle.COLOR)
        } else {
            settings
        }
        background(context, art, kind, prayer ?: Prayer.ISHA, size, look)
        // The phone can reuse the view that showed a message before.
        setViewVisibility(R.id.content, View.VISIBLE)
        setViewVisibility(R.id.message, View.GONE)
        if (quote == null) {
            message(unreadable, settings)
            return@apply
        }
        val scale = settings.fontPercent / 100f
        val density = context.resources.displayMetrics.density
        val maxWidth = (size.width - 2 * PADDING) * density
        val maxHeight = (size.height - 2 * PADDING - GAP) * density
        val sourceArt = source(quote.source, SOURCE_SP * scale, settings.textColor, maxWidth, maxHeight)
        val text = art.paragraph(
            quote.text,
            TEXT_SP * scale * ayahScale(size.width, size.height),
            settings.textColor,
            maxWidth,
            maxHeight - sourceArt.height,
        )
        setImageViewBitmap(R.id.ayah, text)
        setContentDescription(R.id.ayah, quote.text)
        setImageViewBitmap(R.id.source, sourceArt)
        setContentDescription(R.id.source, quote.source)
    }

    /** One line, or several when the source has them. */
    private fun source(text: String, sp: Float, color: Int, maxWidth: Float, maxHeight: Float) =
        if ('\n' in text) {
            art.paragraph(text, sp, color, maxWidth, maxHeight * SOURCE_HEIGHT, WidgetFont.PLEX)
        } else {
            art.line(text, WidgetFont.PLEX, sp, color)
        }

    private fun RemoteViews.message(@StringRes text: Int, settings: WidgetSettings) {
        setViewVisibility(R.id.content, View.GONE)
        setViewVisibility(R.id.message, View.VISIBLE)
        setTextViewText(R.id.message, context.getString(text))
        setTextColor(R.id.message, settings.textColor)
    }

    private companion object {
        /** In dp. Both are also in `widget_ayah.xml`. */
        const val PADDING = 14f
        const val GAP = 6f

        /** The largest size at 4x2. A longer text gets a smaller one. */
        const val TEXT_SP = 26f
        const val SOURCE_SP = 13f

        /** The most that a source of several lines takes of the height. */
        const val SOURCE_HEIGHT = .4f
    }
}

private const val BASE_WIDTH = 350f
private const val BASE_HEIGHT = 176f
private const val MAX_SCALE = 2f

/** How much larger than at 4x2 the text may be in a widget of [width] by [height] dp. */
internal fun ayahScale(width: Float, height: Float): Float =
    sqrt(width * height / (BASE_WIDTH * BASE_HEIGHT)).coerceIn(1f, MAX_SCALE)
