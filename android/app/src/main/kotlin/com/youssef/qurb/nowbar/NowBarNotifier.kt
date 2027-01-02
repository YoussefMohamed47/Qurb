package com.youssef.qurb.nowbar

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import androidx.annotation.StringRes
import androidx.core.app.NotificationCompat
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.adhkar.AdhkarOffer
import com.youssef.qurb.prayer.ExtraItem
import com.youssef.qurb.prayer.PrayerState
import com.youssef.qurb.prayer.PrayerTime
import com.youssef.qurb.prayer.StripItem
import com.youssef.qurb.prayer.clock
import com.youssef.qurb.prayer.prayerName
import com.youssef.qurb.schedule.RefreshReceiver
import com.youssef.qurb.widget.PrayerViews
import java.time.Instant
import java.time.ZoneId

class NowBarNotifier(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)

    /**
     * With an [extra] it counts to sunrise or Duha instead of the next prayer. An [offer] only adds a button:
     * the countdown and the cards stay as they are.
     */
    fun post(
        state: PrayerState,
        strip: List<StripItem>,
        views: PrayerViews,
        extra: ExtraItem?,
        offer: AdhkarOffer?,
    ) {
        if (!manager.areNotificationsEnabled()) return
        createChannel()
        val builder = builder(state, strip, extra)
        offer?.let {
            val open = MainActivity.openIntent(context, it.reading)
            builder.addAction(0, context.getString(it.label), open)
        }
        if (!SamsungExtras.isSamsung) {
            manager.notify(NOTIFICATION_ID, builder.build())
            return
        }
        val nowBar = NowBarViews(context, views)
        addPlainCard(builder, views, nowBar)
        val plain = builder.build()
        val dim = builder.addExtras(SamsungExtras.dimCard()).build()
        builder.addExtras(SamsungExtras.fullCard(context.getColor(R.color.now_bar_card), nowBar.full()))
        cards = mapOf(Card.PLAIN to plain, Card.DIM to dim, Card.FULL to builder.build())
        val isOn = context.getSystemService(PowerManager::class.java).isInteractive
        if (isOn && card == Card.FULL) show(Card.FULL) else screenChanged(isOn)
        NowBarService.start(context)
    }

    /**
     * Samsung builds its card again each time the screen goes on, and draws a dark circle over it if the
     * full card is already there. So the dim card waits while the screen is off, for the Always On Display. The
     * plain card comes when the screen goes on, and the full card covers it a moment later.
     */
    fun screenChanged(isOn: Boolean) {
        handler.removeCallbacksAndMessages(null)
        show(if (isOn) Card.PLAIN else Card.DIM)
        // Without the service, nothing would bring the plain card back when the screen goes off.
        if (isOn) handler.postDelayed({ if (NowBarService.isRunning) show(Card.FULL) }, FULL_CARD_DELAY)
    }

    private fun show(next: Card) {
        val notification = cards[next] ?: return
        card = next
        manager.notify(NOTIFICATION_ID, notification)
    }

    fun cancel() {
        handler.removeCallbacksAndMessages(null)
        cards = emptyMap()
        card = Card.PLAIN
        NowBarService.stop(context)
        manager.cancel(NOTIFICATION_ID)
    }

    /** The notification as the system holds it now, or null if it is not showing. */
    fun posted(): Notification? =
        manager.activeNotifications.firstOrNull { it.id == NOTIFICATION_ID }?.notification

    private fun builder(
        state: PrayerState,
        strip: List<StripItem>,
        extra: ExtraItem?,
    ): NotificationCompat.Builder {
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
                .setContentTitle(extra?.extra?.arabicName ?: name(state.next))
                .setContentText(
                    // Sunrise and Duha have no adhan.
                    extra?.let { clock(it.at) }
                        ?: context.getString(R.string.adhan_at, clock(state.next.at)),
                )
                .setWhen((extra?.at ?: state.next.at).toEpochMilli())
                .setShowWhen(true)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)

            is PrayerState.AdhanNow -> builder
                .setContentTitle(context.getString(R.string.adhan_now, name(state.current)))
                .setContentText(
                    context.getString(
                        R.string.next_prayer_at,
                        name(state.next),
                        clock(state.next.at),
                    ),
                )
                .setShowWhen(false)
                .setShortCriticalText(name(state.current))
        }
        return builder
    }

    private fun addPlainCard(
        builder: NotificationCompat.Builder,
        prayerViews: PrayerViews,
        nowBar: NowBarViews,
    ) {
        // The extra opens the Now Bar to any app, but it also draws the Gemini colours around our card.
        if (!SamsungExtras.allAppsAllowed(context)) {
            builder.addExtras(SamsungExtras.automation(context.packageName))
        }
        builder.addExtras(
            SamsungExtras.plainCard(prayerViews.chip(), nowBar.plain(), nowBar.open()),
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

    private fun name(time: PrayerTime): String = prayerName(time.prayer, time.at, ZoneId.systemDefault())

    private fun clock(at: Instant): String = clock(at, ZoneId.systemDefault())

    @get:StringRes
    private val AdhkarOffer.label: Int
        get() = when (this) {
            AdhkarOffer.AFTER_PRAYER -> R.string.offer_after_prayer
            AdhkarOffer.MORNING -> R.string.offer_morning
            AdhkarOffer.EVENING -> R.string.offer_evening
        }

    /** The same notification in the three looks of `SamsungExtras`. */
    private enum class Card { PLAIN, DIM, FULL }

    companion object {
        private const val CHANNEL_ID = "now_bar"
        const val NOTIFICATION_ID = 1

        /** In milliseconds. Samsung's card was ready within 0.2 s on the S25 FE. */
        private const val FULL_CARD_DELAY = 300L

        private val handler = Handler(Looper.getMainLooper())
        private var cards: Map<Card, Notification> = emptyMap()
        private var card = Card.PLAIN

        /** The card on the screen now, or null. */
        val shown: Notification? get() = cards[card]
    }
}
