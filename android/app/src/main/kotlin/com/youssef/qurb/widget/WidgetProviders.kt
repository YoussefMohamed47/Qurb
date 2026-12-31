package com.youssef.qurb.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.schedule.PrayerRefresher

/** Android knows each kind of widget by its class. [PrayerWidgets] fills them all. */
abstract class PrayerWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        PrayerRefresher.refresh(context)

    /** The user changed the size of the widget. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = PrayerRefresher.refresh(context)

    override fun onDeleted(context: Context, ids: IntArray) {
        ids.forEach(QurbStore(context)::removeWidget)
    }
}

/** 4x2: next prayer, countdown, area, and the five prayers with bars. */
class PrayerWidget : PrayerWidgetProvider()

/** 2x2: next prayer and countdown in a ring that fills. */
class RingWidget : PrayerWidgetProvider()

/** 4x1: next prayer and countdown on a background that fills. */
class PillWidget : PrayerWidgetProvider()

/** 2x3: the five times. */
class ListWidget : PrayerWidgetProvider()

/** 4x2 down to 2x2: one ayah with its source. */
class AyahWidget : PrayerWidgetProvider()

/** 4x2 down to 2x2: one dhikr with its source. */
class DhikrWidget : PrayerWidgetProvider()
