package com.youssef.qurb.adhan

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import androidx.core.app.NotificationCompat
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.data.HadithStore
import com.youssef.qurb.notice.addTextActions
import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.ExtraTimeAt
import java.time.ZoneId

/** The whole [hadith] with its source and grade, as it is shown, copied and shared. */
fun withSource(context: Context, hadith: Hadith): String =
    "${hadith.text}\n\n" + context.getString(R.string.hadith_source, hadith.attribution, hadith.grade)

/** Sunrise and Duha: a normal notification with the phone's own sound, never an adhan. */
class ExtraNotifier(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)

    fun announce(time: ExtraTimeAt) {
        if (!manager.areNotificationsEnabled()) return
        createChannel()
        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_now_bar)
            .setWhen(time.at.toEpochMilli())
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(MainActivity.openIntent(context))
            .setAutoCancel(true)
        when (time.extra) {
            // Prayer is forbidden while the sun rises, so this one only tells the time.
            ExtraTime.SUNRISE -> builder.setContentTitle(context.getString(R.string.sunrise_now))
            ExtraTime.DUHA -> {
                builder.setContentTitle(context.getString(R.string.duha_now))
                val day = time.at.atZone(ZoneId.systemDefault()).toLocalDate()
                hadithOf(day, HadithStore.duha(context))?.let { addHadith(builder, it) }
            }
        }
        manager.notify(NOTIFICATION_ID, builder.build())
    }

    /** The closed notification cuts its text, so the grading also shows beside the app name. */
    private fun addHadith(builder: NotificationCompat.Builder, hadith: Hadith) {
        val withSource = withSource(context, hadith)
        builder.setContentText(hadith.text)
            .setSubText(gradingOf(hadith))
            .setStyle(NotificationCompat.BigTextStyle().bigText(withSource))
            .setContentIntent(MainActivity.openHadith(context, NOTIFICATION_ID, hadith))
            .addTextActions(context, NOTIFICATION_ID, withSource)
    }

    private fun createChannel() = manager.createNotificationChannel(
        NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.extra_channel),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply { lockscreenVisibility = Notification.VISIBILITY_PUBLIC },
    )

    private companion object {
        const val NOTIFICATION_ID = 3
        const val CHANNEL_ID = "extra_times"
    }
}
