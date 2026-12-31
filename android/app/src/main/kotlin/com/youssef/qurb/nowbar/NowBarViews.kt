package com.youssef.qurb.nowbar

import android.content.Context
import android.util.SizeF
import android.widget.RemoteViews
import androidx.annotation.ColorRes
import com.youssef.qurb.R
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.widget.PrayerViews
import com.youssef.qurb.widget.WidgetElement
import com.youssef.qurb.widget.WidgetKind
import com.youssef.qurb.widget.WidgetSettings

@get:ColorRes
val Prayer.color: Int
    get() = when (this) {
        Prayer.FAJR -> R.color.fajr
        Prayer.DHUHR -> R.color.dhuhr
        Prayer.ASR -> R.color.asr
        Prayer.MAGHRIB -> R.color.maghrib
        Prayer.ISHA -> R.color.isha
    }

/** The custom views of variant C, drawn like the widgets. Sizes were measured on a Galaxy A27. */
class NowBarViews(private val context: Context, private val views: PrayerViews) {
    val color: Int get() = views.color

    /** The Now Bar before a tap: the name and the countdown on a background that fills. */
    fun closed(): RemoteViews =
        views.of(WidgetKind.PILL, CLOSED, WidgetSettings(fontPercent = 65, cornerRadius = 30))

    /** The Now Bar after a tap: the painted sky with the five prayers. */
    fun open(): RemoteViews = RemoteViews(context.packageName, R.layout.now_bar_card).apply {
        removeAllViews(R.id.card)
        val settings = WidgetSettings(cornerRadius = OPEN_RADIUS, hidden = WidgetElement.DATE)
        addView(R.id.card, views.of(WidgetKind.FULL, OPEN, settings))
    }

    private companion object {
        /** The radius of Samsung's own card. Samsung does not cut our corners. */
        const val OPEN_RADIUS = 36

        val CLOSED = SizeF(225f, 59f)

        /** The height is also in `now_bar_card.xml`. */
        val OPEN = SizeF(340f, 160f)
    }
}
