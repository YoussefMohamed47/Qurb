package com.youssef.qurb.widget

import android.content.Context
import android.util.SizeF
import android.widget.RemoteViews
import com.youssef.qurb.R
import com.youssef.qurb.data.AyahStore
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.arabicDigits
import com.youssef.qurb.quran.Passage
import com.youssef.qurb.quran.passageAt
import com.youssef.qurb.quran.passagesFor
import java.time.Instant

/** The ayah of [now]. [prayer] gives the colour. It is null while the place is unknown. */
class AyahViews(
    private val context: Context,
    private val prayer: Prayer?,
    private val now: Instant,
) {
    fun of(size: SizeF, settings: WidgetSettings, taps: Int = 0): RemoteViews {
        val passage = AyahStore.all(context)
            ?.let { passageAt(now, passagesFor(size.width, size.height, it), taps) }
        return QuoteViews(context, prayer).of(
            WidgetKind.AYAH,
            size,
            settings,
            passage?.let { SourcedText(it.text, sourceOf(it)) },
            R.string.widget_ayah_unreadable,
        )
    }

    private fun sourceOf(passage: Passage): String {
        val first = passage.ayat.first()
        val from = arabicDigits(first.ref.ayah)
        if (passage.ayat.size == 1) return context.getString(R.string.ayah_source, first.surahName, from)
        val to = arabicDigits(passage.ayat.last().ref.ayah)
        return context.getString(R.string.ayat_source, first.surahName, from, to)
    }
}
