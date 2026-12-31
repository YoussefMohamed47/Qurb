package com.youssef.qurb.nowbar

import android.content.Context
import android.os.SystemClock
import android.widget.RemoteViews
import androidx.annotation.ColorRes
import com.youssef.qurb.R
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import com.youssef.qurb.prayer.StripItem
import java.time.Instant

@get:ColorRes
val Prayer.color: Int
    get() = when (this) {
        Prayer.FAJR -> R.color.fajr
        Prayer.DHUHR -> R.color.dhuhr
        Prayer.ASR -> R.color.asr
        Prayer.MAGHRIB -> R.color.maghrib
        Prayer.ISHA -> R.color.isha
    }

/** The custom views of variant C. */
class PrayerStripViews(private val context: Context) {

    /** Five columns: the name, its bar, and its time. */
    fun strip(items: List<StripItem>, clock: (Instant) -> String): RemoteViews {
        val strip = RemoteViews(context.packageName, R.layout.now_bar_strip)
        strip.removeAllViews(R.id.strip)
        for (item in items) {
            val column = RemoteViews(context.packageName, R.layout.now_bar_strip_item)
            column.setTextViewText(R.id.name, item.prayer.arabicName)
            column.setTextViewText(R.id.time, clock(item.at))
            column.setProgressBar(R.id.bar, 100, item.progress, false)
            column.setColorStateList(R.id.bar, "setProgressTintList", item.prayer.color)
            strip.addView(R.id.strip, column)
        }
        return strip
    }

    /** "Name 57:48". The system counts down by itself. */
    fun countdown(next: PrayerTime, now: Instant): RemoteViews {
        val base = SystemClock.elapsedRealtime() + next.at.toEpochMilli() - now.toEpochMilli()
        return RemoteViews(context.packageName, R.layout.now_bar_countdown).apply {
            setChronometer(R.id.countdown, base, "${next.prayer.arabicName}  %s", true)
            setChronometerCountDown(R.id.countdown, true)
        }
    }
}
