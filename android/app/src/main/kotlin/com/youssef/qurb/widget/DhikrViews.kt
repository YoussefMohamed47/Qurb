package com.youssef.qurb.widget

import android.content.Context
import android.util.SizeF
import android.widget.RemoteViews
import com.youssef.qurb.R
import com.youssef.qurb.adhkar.adhkarFor
import com.youssef.qurb.adhkar.dhikrAt
import com.youssef.qurb.adhkar.sourceOf
import com.youssef.qurb.data.DhikrStore
import com.youssef.qurb.prayer.Prayer
import java.time.Instant

/** The dhikr of [now]. [prayer] gives the colour. It is null while the place is unknown. */
class DhikrViews(
    private val context: Context,
    private val prayer: Prayer?,
    private val now: Instant,
) {
    fun of(size: SizeF, settings: WidgetSettings, taps: Int = 0): RemoteViews {
        val dhikr = DhikrStore.all(context)
            ?.let { dhikrAt(now, adhkarFor(size.width, size.height, it), taps) }
        return QuoteViews(context, prayer).of(
            WidgetKind.DHIKR,
            size,
            settings,
            // The chapter says when it is said.
            dhikr?.let { SourcedText(it.text, "${it.chapter}\n${sourceOf(context, it)}") },
            R.string.widget_dhikr_unreadable,
        )
    }
}
