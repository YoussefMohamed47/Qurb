package com.youssef.qurb.widget

import android.content.Context
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import com.youssef.qurb.R
import com.youssef.qurb.prayer.Prayer

/** Paints the style of [settings] in the colours of [prayer], and rounds the corners. */
internal fun RemoteViews.background(
    context: Context,
    art: PrayerArt,
    kind: WidgetKind,
    prayer: Prayer,
    size: SizeF,
    settings: WidgetSettings,
    extraGround: Float = 0f,
) {
    val radius = minOf(settings.cornerRadius.toFloat(), size.width / 2, size.height / 2)
    setViewOutlinePreferredRadius(android.R.id.background, radius, TypedValue.COMPLEX_UNIT_DIP)
    val alpha = 255 * (100 - settings.transparency) / 100
    setViewVisibility(
        R.id.sky,
        if (settings.style == WidgetStyle.TEXT) View.GONE else View.VISIBLE,
    )
    when (settings.style) {
        WidgetStyle.SKY -> {
            setImageViewBitmap(R.id.sky, art.background(kind, prayer, size, extraGround))
            setInt(R.id.sky, "setImageAlpha", alpha)
        }
        WidgetStyle.COLOR -> {
            setImageViewBitmap(R.id.sky, art.plain(settings.backgroundColor ?: art.color(prayer)))
            setInt(R.id.sky, "setImageAlpha", alpha)
        }
        WidgetStyle.GLASS -> {
            val tint = settings.backgroundColor ?: context.getColor(R.color.glass)
            setImageViewBitmap(R.id.sky, art.glass(tint, alpha, size, radius))
        }
        WidgetStyle.TEXT -> Unit
    }
}
