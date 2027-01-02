package com.youssef.qurb.schedule

import android.app.AlarmManager
import android.content.Context
import android.util.Log
import com.youssef.qurb.adhan.AdhanNotifier
import com.youssef.qurb.adhan.ExtraNotifier
import com.youssef.qurb.adhan.adhanToAnnounce
import com.youssef.qurb.adhan.extraToAnnounce
import com.youssef.qurb.adhan.nextExtraNotice
import com.youssef.qurb.adhan.silencedPrayers
import com.youssef.qurb.adhkar.HourlyNotifier
import com.youssef.qurb.adhkar.hourToPost
import com.youssef.qurb.adhkar.nextHourAfter
import com.youssef.qurb.adhkar.offerAt
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.nowbar.NowBarNotifier
import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.ExtraTimeAt
import com.youssef.qurb.prayer.PrayerState
import com.youssef.qurb.prayer.PrayerTime
import com.youssef.qurb.prayer.StripItem
import com.youssef.qurb.prayer.extraCountdownAt
import com.youssef.qurb.prayer.extraItemsAt
import com.youssef.qurb.prayer.nowBarChangesAt
import com.youssef.qurb.prayer.stateAt
import com.youssef.qurb.prayer.stripAt
import com.youssef.qurb.widget.PrayerViews
import com.youssef.qurb.widget.PrayerWidgets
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
        timesAround(context, now)?.let {
            val strip = stripAt(now, it)
            PrayerViews(context, stateAt(now, it), strip, extraTimes(context, strip), now)
        }

    /** Sunrise and Duha of the day in [strip]. Empty while the place is unknown. */
    fun extraTimes(context: Context, strip: List<StripItem>): List<ExtraTimeAt> =
        if (strip.isEmpty()) {
            emptyList()
        } else {
            QurbStore(context).calculator()?.extraTimesOf(strip, ZoneId.systemDefault()).orEmpty()
        }

    private fun timesAround(context: Context, now: Instant): List<PrayerTime>? =
        QurbStore(context).calculator()?.timesAround(now, ZoneId.systemDefault())

    @Synchronized
    fun refresh(context: Context, withAdhanSound: Boolean = true) {
        val now = Instant.now()
        val notifier = NowBarNotifier(context)
        val store = QurbStore(context)
        val nextDhikr =
            if (store.isHourlyDhikrOn) nextHourAfter(now, ZoneId.systemDefault()) else null
        val times = timesAround(context, now)
        if (times == null) {
            // The place is unknown, so show nothing instead of guessing a city.
            notifier.cancel()
            // An ayah and a dhikr need no place, so they keep changing.
            nextDhikr?.let { setAlarm(context, it) }
            if (PrayerWidgets.placed(context).any { it.kind.isText }) setProgressAlarm(context, now)
            PrayerWidgets.show(context, null, now)
            postDhikr(context, now)
            return
        }
        val state = stateAt(now, times)
        val strip = stripAt(now, times)
        val extras = extraTimes(context, strip)
        val nowBarExtra =
            extraCountdownAt(now, state, extraItemsAt(now, strip, extras, store.nowBarExtraTimes))
        val nextChange = nowBarChangesAt(state, nowBarExtra)
        val nextNotice = nextExtraNotice(now, extras, store.extraNoticeOff) ?: nextChange
        // The alarm comes first: a failed notification must not break the chain.
        setAlarm(context, minOf(nextChange, nextNotice, nextDhikr ?: nextChange))
        setProgressAlarm(context, now)
        val views = PrayerViews(context, state, strip, extras, now)
        if (now >= store.hiddenUntil) {
            val nowBarViews = PrayerViews(context, state, strip, extras, now, nowBarExtra)
            // The progress alarm brings a new offer, some minutes late at most: it is not worth waking the phone.
            val sunrise = extras.find { it.extra == ExtraTime.SUNRISE }?.at
            notifier.post(state, strip, nowBarViews, nowBarExtra, offerAt(now, times, sunrise))
        }
        PrayerWidgets.show(context, views, now)
        announceAdhan(context, now, times, withAdhanSound)
        announceExtra(context, now, extras)
        postDhikr(context, now)
    }

    /** Last in the refresh, so the Now Bar and the widgets never wait for it or fail with it. */
    private fun announceAdhan(
        context: Context,
        now: Instant,
        times: List<PrayerTime>,
        withSound: Boolean,
    ) {
        val store = QurbStore(context)
        val off = silencedPrayers(store.adhanOff, store.virtueOff)
        val adhan = adhanToAnnounce(now, times, store.lastAnnouncedAdhan, off) ?: return
        // Saved first: a notification that fails is not tried again and again.
        store.lastAnnouncedAdhan = adhan.at
        try {
            AdhanNotifier(context).announce(adhan, withSound)
        } catch (error: RuntimeException) {
            Log.w("Qurb", "The adhan notification failed: ${error.javaClass.simpleName}")
        }
    }

    private fun announceExtra(context: Context, now: Instant, extras: List<ExtraTimeAt>) {
        val store = QurbStore(context)
        val time = extraToAnnounce(now, extras, store::lastExtraNotice, store.extraNoticeOff) ?: return
        store.saveLastExtraNotice(time)
        try {
            ExtraNotifier(context).announce(time)
        } catch (error: RuntimeException) {
            Log.w("Qurb", "The sunrise or Duha notification failed: ${error.javaClass.simpleName}")
        }
    }

    private fun postDhikr(context: Context, now: Instant) {
        val store = QurbStore(context)
        if (!store.isHourlyDhikrOn) return
        val hour = hourToPost(now, ZoneId.systemDefault(), store.lastDhikrHour) ?: return
        store.lastDhikrHour = hour
        try {
            HourlyNotifier(context).post(hour)
        } catch (error: RuntimeException) {
            Log.w("Qurb", "The hourly dhikr failed: ${error.javaClass.simpleName}")
        }
    }

    /** The one exact alarm. It wakes the phone. */
    private fun setAlarm(context: Context, at: Instant) =
        context.getSystemService(AlarmManager::class.java).setExactAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            at.toEpochMilli(),
            RefreshReceiver.alarmIntent(context),
        )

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

    fun showAgain(context: Context, withAdhanSound: Boolean = true) {
        QurbStore(context).hiddenUntil = Instant.EPOCH
        refresh(context, withAdhanSound)
    }

    /** Called when the user swipes the notification away. */
    fun hideUntilNextAdhan(context: Context) {
        currentState(context)?.let { QurbStore(context).hiddenUntil = it.next.at }
        NowBarNotifier(context).cancel()
    }
}
