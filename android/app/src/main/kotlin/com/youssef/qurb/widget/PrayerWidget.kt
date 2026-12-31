package com.youssef.qurb.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.os.Bundle
import android.os.SystemClock
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.prayer.PrayerState
import com.youssef.qurb.prayer.StripItem
import com.youssef.qurb.prayer.shortClock
import com.youssef.qurb.schedule.PrayerRefresher
import java.time.Instant
import java.time.ZoneId

/** The 4x2 widget: next prayer, countdown, area, and the five prayers with bars. */
class PrayerWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        PrayerRefresher.refresh(context)

    /** The user changed the size of the widget. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = PrayerRefresher.refresh(context)

    companion object {
        private val DEFAULT_SIZE = SizeF(350f, 176f)

        /** Called by [PrayerRefresher] only. */
        fun show(context: Context, state: PrayerState, strip: List<StripItem>, now: Instant) {
            val art = PrayerArt(context)
            updateAll(context) { size -> views(context, art, size, state, strip, now) }
        }

        fun showNoPlace(context: Context) = updateAll(context) {
            RemoteViews(context.packageName, R.layout.widget_no_place)
        }

        private fun updateAll(context: Context, build: (SizeF) -> RemoteViews) {
            val manager = AppWidgetManager.getInstance(context)
            for (id in manager.getAppWidgetIds(ComponentName(context, PrayerWidget::class.java))) {
                val views = build(sizeOf(manager.getAppWidgetOptions(id)))
                views.setOnClickPendingIntent(
                    android.R.id.background,
                    MainActivity.openIntent(context),
                )
                manager.updateAppWidget(id, views)
            }
        }

        /** The size in portrait, in dp. A host may not report one. */
        private fun sizeOf(options: Bundle): SizeF {
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            return if (width > 0 && height > 0) SizeF(width.toFloat(), height.toFloat()) else DEFAULT_SIZE
        }

        private fun views(
            context: Context,
            art: PrayerArt,
            size: SizeF,
            state: PrayerState,
            strip: List<StripItem>,
            now: Instant,
        ): RemoteViews {
            val shown = state.shown.prayer
            val views = RemoteViews(context.packageName, R.layout.widget_prayer)
            views.setImageViewBitmap(R.id.sky, art.sky(shown, size))
            views.setImageViewBitmap(R.id.title, art.title(shown))
            views.setContentDescription(R.id.title, shown.arabicName)
            views.setTextViewText(R.id.area, QurbStore(context).areaName.orEmpty())

            val counting = state is PrayerState.Countdown
            views.setViewVisibility(R.id.countdown, if (counting) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.adhan_now, if (counting) View.GONE else View.VISIBLE)
            val left = state.next.at.toEpochMilli() - now.toEpochMilli()
            views.setChronometerCountDown(R.id.countdown, true)
            views.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + left, null, counting)

            views.removeAllViews(R.id.strip)
            for (item in strip) {
                val column = RemoteViews(context.packageName, R.layout.widget_prayer_item)
                column.setTextViewText(R.id.name, item.prayer.plainName)
                column.setTextViewText(R.id.time, shortClock(item.at, ZoneId.systemDefault()))
                column.setProgressBar(R.id.bar, 100, item.progress, false)
                if (item.prayer == shown) {
                    column.setColorStateList(R.id.bar, "setProgressTintList", R.color.sun)
                }
                views.addView(R.id.strip, column)
            }
            return views
        }
    }
}
