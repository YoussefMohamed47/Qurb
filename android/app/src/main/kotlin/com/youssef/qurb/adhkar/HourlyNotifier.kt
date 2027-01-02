package com.youssef.qurb.adhkar

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import androidx.annotation.StringRes
import androidx.core.app.NotificationCompat
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.data.DhikrStore
import com.youssef.qurb.notice.addTextActions
import com.youssef.qurb.prayer.arabicDigits
import java.time.Instant

/** The dhikr of the hour: a normal notification with the phone's own sound. A new one replaces the last one. */
class HourlyNotifier(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)

    fun post(hour: Instant) {
        if (!manager.areNotificationsEnabled()) return
        val dhikr = DhikrStore.all(context)?.let { dhikrOfHour(hour, it) } ?: return
        createChannel()
        val withSource = "${dhikr.text}\n\n${sourceOf(context, dhikr)}"
        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_now_bar)
            .setContentTitle(dhikr.chapter)
            .setContentText(dhikr.text)
            // Beside the app name, so the grading also shows while the text is cut. It has little room there.
            .setSubText(context.getString(dhikr.grading.shortText))
            .setStyle(NotificationCompat.BigTextStyle().bigText(withSource))
            // Never copied or shared without its source.
            .addTextActions(context, NOTIFICATION_ID, withSource)
            .setWhen(hour.toEpochMilli())
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(MainActivity.openIntent(context, dhikr.chapterId.toString()))
            .setAutoCancel(true)
            .build()
        manager.notify(NOTIFICATION_ID, notification)
    }

    /** Called when the user switches it off. */
    fun cancel() = manager.cancel(NOTIFICATION_ID)

    private fun createChannel() = manager.createNotificationChannel(
        NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.dhikr_channel),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply { lockscreenVisibility = Notification.VISIBILITY_PUBLIC },
    )

    private companion object {
        const val NOTIFICATION_ID = 4
        const val CHANNEL_ID = "hourly_dhikr"
    }
}

/** The book, the number of [dhikr] in it, and its grading. */
fun sourceOf(context: Context, dhikr: Dhikr): String = context.getString(
    R.string.dhikr_source,
    arabicDigits(dhikr.id),
    context.getString(dhikr.grading.text),
)

@get:StringRes
private val Grading.text: Int
    get() = when (this) {
        Grading.SAHIHAYN -> R.string.grading_sahihayn
        Grading.GRADED -> R.string.grading_graded
        Grading.DORAR -> R.string.grading_dorar
    }

@get:StringRes
private val Grading.shortText: Int
    get() = when (this) {
        Grading.SAHIHAYN -> R.string.grading_sahihayn_short
        Grading.GRADED, Grading.DORAR -> R.string.grading_graded_short
    }
