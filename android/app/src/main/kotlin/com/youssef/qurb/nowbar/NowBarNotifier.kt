package com.youssef.qurb.nowbar

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import androidx.core.app.NotificationCompat
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.prayer.PrayerState
import com.youssef.qurb.prayer.StripItem
import com.youssef.qurb.prayer.shortClock
import com.youssef.qurb.schedule.RefreshReceiver
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale

class NowBarNotifier(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)

    fun post(state: PrayerState, strip: List<StripItem>) {
        if (!manager.areNotificationsEnabled()) return
        createChannel()
        manager.notify(NOTIFICATION_ID, build(state, strip))
    }

    fun cancel() = manager.cancel(NOTIFICATION_ID)

    /** The notification as the system holds it now, or null if it is not showing. */
    fun posted(): Notification? =
        manager.activeNotifications.firstOrNull { it.id == NOTIFICATION_ID }?.notification

    private fun build(state: PrayerState, strip: List<StripItem>): Notification {
        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_now_bar)
            .setOngoing(true)
            .setRequestPromotedOngoing(true)
            .setOnlyAlertOnce(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(MainActivity.openIntent(context))
            .setDeleteIntent(RefreshReceiver.dismissedIntent(context))
            .setStyle(progress(strip))
        when (state) {
            is PrayerState.Countdown -> builder
                .setContentTitle(state.next.prayer.arabicName)
                .setContentText(context.getString(R.string.adhan_at, clock(state.next.at)))
                .setWhen(state.next.at.toEpochMilli())
                .setShowWhen(true)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)

            is PrayerState.AdhanNow -> builder
                .setContentTitle(
                    context.getString(R.string.adhan_now, state.current.prayer.arabicName),
                )
                .setContentText(
                    context.getString(
                        R.string.next_prayer_at,
                        state.next.prayer.arabicName,
                        clock(state.next.at),
                    ),
                )
                .setShowWhen(false)
                .setShortCriticalText(state.current.prayer.arabicName)
        }
        if (SamsungExtras.isSamsung) addSamsungExtras(builder, state, strip)
        return builder.build()
    }

    private fun addSamsungExtras(
        builder: NotificationCompat.Builder,
        state: PrayerState,
        strip: List<StripItem>,
    ) {
        val variant = QurbStore(context).variant
        if (variant == NowBarVariant.OFFICIAL) return
        builder.addExtras(SamsungExtras.automation(context.packageName))
        if (variant != NowBarVariant.CUSTOM) return
        val views = PrayerStripViews(context)
        builder.addExtras(
            SamsungExtras.customViews(
                strip = views.strip(strip) { shortClock(it, ZoneId.systemDefault()) },
                countdown = (state as? PrayerState.Countdown)
                    ?.let { views.countdown(it.next, Instant.now()) },
            ),
        )
    }

    /** One bar in five parts. Android allows no text under the parts. */
    private fun progress(strip: List<StripItem>) = NotificationCompat.ProgressStyle()
        .setStyledByProgress(true)
        .setProgressSegments(
            strip.map {
                NotificationCompat.ProgressStyle.Segment(100)
                    .setColor(context.getColor(it.prayer.color))
            },
        )
        .setProgress(strip.sumOf { it.progress })

    /** Default importance keeps it on the lock screen. It has no sound: there is no adhan audio. */
    private fun createChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.now_bar_channel),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    private fun clock(at: Instant): String = CLOCK.format(at.atZone(ZoneId.systemDefault()))

    private companion object {
        const val CHANNEL_ID = "now_bar"
        const val NOTIFICATION_ID = 1
        val CLOCK: DateTimeFormatter =
            DateTimeFormatter.ofPattern("h:mm a", Locale.forLanguageTag("ar-EG"))
    }
}
