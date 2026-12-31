package com.youssef.qurb.widget

import android.content.Context
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import androidx.annotation.StringRes
import com.youssef.qurb.R
import com.youssef.qurb.data.AyahStore
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.arabicDigits
import com.youssef.qurb.quran.passageAt
import com.youssef.qurb.quran.passagesFor
import java.time.Instant
import kotlin.math.sqrt

/** Draws the ayah of [now]. [prayer] gives the colour. It is null while the place is unknown. */
class AyahViews(
    private val context: Context,
    private val prayer: Prayer?,
    private val now: Instant,
) {
    private val art = PrayerArt(context)

    fun of(size: SizeF, settings: WidgetSettings, taps: Int = 0): RemoteViews =
        RemoteViews(context.packageName, R.layout.widget_ayah).apply {
            // Without a place the sky is unknown, so one fixed colour takes its place.
            val look = if (prayer == null && settings.style == WidgetStyle.SKY) {
                settings.copy(style = WidgetStyle.COLOR)
            } else {
                settings
            }
            background(context, art, WidgetKind.AYAH, prayer ?: Prayer.ISHA, size, look)
            // The phone can reuse the view that showed a message before.
            setViewVisibility(R.id.content, View.VISIBLE)
            setViewVisibility(R.id.message, View.GONE)
            val all = AyahStore.all(context)
            if (all == null) {
                message(R.string.widget_ayah_unreadable, settings)
                return@apply
            }
            val passage = passageAt(now, passagesFor(size.width, size.height, all), taps)
            val first = passage.ayat.first()
            val from = arabicDigits(first.ref.ayah)
            val source = if (passage.ayat.size == 1) {
                context.getString(R.string.ayah_source, first.surahName, from)
            } else {
                val to = arabicDigits(passage.ayat.last().ref.ayah)
                context.getString(R.string.ayat_source, first.surahName, from, to)
            }
            val scale = settings.fontPercent / 100f
            val sourceArt = art.line(source, WidgetFont.PLEX, SOURCE_SP * scale, settings.textColor)
            val density = context.resources.displayMetrics.density
            val text = art.paragraph(
                passage.text,
                AYAH_SP * scale * ayahScale(size.width, size.height),
                settings.textColor,
                (size.width - 2 * PADDING) * density,
                (size.height - 2 * PADDING - GAP) * density - sourceArt.height,
            )
            setImageViewBitmap(R.id.ayah, text)
            setContentDescription(R.id.ayah, passage.text)
            setImageViewBitmap(R.id.source, sourceArt)
            setContentDescription(R.id.source, source)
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

        /** The largest size at 4x2. A longer ayah gets a smaller one. */
        const val AYAH_SP = 26f
        const val SOURCE_SP = 13f
    }
}

private const val BASE_WIDTH = 350f
private const val BASE_HEIGHT = 176f
private const val MAX_SCALE = 2f

/** How much larger than at 4x2 the text may be in a widget of [width] by [height] dp. */
internal fun ayahScale(width: Float, height: Float): Float =
    sqrt(width * height / (BASE_WIDTH * BASE_HEIGHT)).coerceIn(1f, MAX_SCALE)
