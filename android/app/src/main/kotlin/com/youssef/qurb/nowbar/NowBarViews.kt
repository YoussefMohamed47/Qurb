package com.youssef.qurb.nowbar

import android.content.Context
import android.util.SizeF
import android.widget.RemoteViews
import androidx.annotation.ColorRes
import com.youssef.qurb.R
import com.youssef.qurb.data.QurbStore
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

/** The custom views of the Now Bar, drawn like the widgets. The open size was measured on a Galaxy A27. */
class NowBarViews(private val context: Context, private val views: PrayerViews) {
    private val extraTimes = QurbStore(context).nowBarExtraTimes

    /** The closed Now Bar until [full] covers it, and the card in the shade, where the five prayers show. */
    fun plain(): RemoteViews = RemoteViews(context.packageName, R.layout.now_bar_content).apply {
        removeAllViews(R.id.card)
        addView(R.id.card, views.nowBarPlain(PLAIN, WidgetSettings(fontPercent = 65)))
        views.fillStrip(this, WidgetSettings(fontPercent = 85, extraTimes = extraTimes))
    }

    /** The closed Now Bar over the whole card. */
    fun full(): RemoteViews = views.nowBarFull(FULL)

    /** The Now Bar after a tap: the painted sky with the five prayers. */
    fun open(): RemoteViews = RemoteViews(context.packageName, R.layout.now_bar_card).apply {
        removeAllViews(R.id.card)
        val settings = WidgetSettings(
            cornerRadius = OPEN_RADIUS,
            hidden = WidgetElement.DATE,
            extraTimes = extraTimes,
        )
        addView(R.id.card, views.of(WidgetKind.FULL, OPEN, settings))
    }

    private companion object {
        /** The radius of Samsung's own card. Samsung does not cut our corners. */
        const val OPEN_RADIUS = 36

        /** Both were measured on the S25 FE. `now_bar_content.xml` leaves 6dp above and below. */
        val PLAIN = SizeF(154f, 48f)
        val FULL = SizeF(197f, 60f)

        /** The height is also in `now_bar_card.xml`. */
        val OPEN = SizeF(340f, 160f)
    }
}
