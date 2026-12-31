package com.youssef.qurb.schedule

import android.app.AlarmManager
import android.content.Context
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.nowbar.NowBarNotifier
import com.youssef.qurb.prayer.PrayerState
import com.youssef.qurb.prayer.PrayerTime
import com.youssef.qurb.prayer.StripItem
import com.youssef.qurb.prayer.stateAt
import com.youssef.qurb.prayer.stripAt
import com.youssef.qurb.widget.PrayerViews
import com.youssef.qurb.widget.PrayerWidgets
import com.youssef.qurb.widget.WidgetKind
import java.time.Duration
import java.time.Instant
import java.time.ZoneId

/** The one path that updates the Now Bar and the widgets, and sets the next alarm. Every trigger calls it. */
object PrayerRefresher {
    private val PROGRESS_STEP: Duration = Duration.ofMinutes(5)

    fun currentState(context: Context, now: Instant = Instant.now()): PrayerState? =
        timesAround(context, now)?.let { stateAt(now, it) }

    /** Empty while the place is unknown. */
    fun currentStrip(context: Context, now: Instant = Instant.now()): List<StripItem> =
        timesAround(context, now)?.let { stripAt(now, it) }.orEmpty()

    /** Null while the place is unknown. */
    fun currentViews(context: Context, now: Instant = Instant.now()): PrayerViews? =
        timesAround(context, now)
            ?.let { PrayerViews(context, stateAt(now, it), stripAt(now, it), now) }

    private fun timesAround(context: Context, now: Instant): List<PrayerTime>? =
        QurbStore(context).calculator()?.timesAround(now, ZoneId.systemDefault())

    @Synchronized
    fun refresh(context: Context) {
        val now = Instant.now()
        val notifier = NowBarNotifier(context)
        val times = timesAround(context, now)
        if (times == null) {
            // The place is unknown, so show nothing instead of guessing a city.
            notifier.cancel()
            // An ayah needs no place, so it keeps changing.
            if (PrayerWidgets.placed(context).any { it.kind == WidgetKind.AYAH }) {
                setProgressAlarm(context, now)
            }
            PrayerWidgets.show(context, null, now)
            return
        }
        val state = stateAt(now, times)
        // The alarm comes first: a failed notification must not break the chain.
        val alarms = context.getSystemService(AlarmManager::class.java)
        alarms.setExactAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            state.changesAt.toEpochMilli(),
            RefreshReceiver.alarmIntent(context),
        )
        setProgressAlarm(context, now)
        val strip = stripAt(now, times)
        val views = PrayerViews(context, state, strip, now)
        if (now >= QurbStore(context).hiddenUntil) notifier.post(state, strip, views)
        PrayerWidgets.show(context, views, now)
    }

    /**
     * This one only moves the bars and changes the ayah, so it never wakes the phone. If it is due while
     * the phone sleeps, it runs when the phone wakes.
     */
    private fun setProgressAlarm(context: Context, now: Instant) =
        context.getSystemService(AlarmManager::class.java).set(
            AlarmManager.RTC,
            (now + PROGRESS_STEP).toEpochMilli(),
            RefreshReceiver.progressIntent(context),
        )

    fun showAgain(context: Context) {
        QurbStore(context).hiddenUntil = Instant.EPOCH
        refresh(context)
    }

    /** Called when the user swipes the notification away. */
    fun hideUntilNextAdhan(context: Context) {
        currentState(context)?.let { QurbStore(context).hiddenUntil = it.next.at }
        NowBarNotifier(context).cancel()
    }
}
