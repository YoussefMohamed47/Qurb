package com.youssef.qurb.adhan

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import androidx.core.app.NotificationCompat
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.data.HadithStore
import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.ExtraTimeAt
import java.time.ZoneId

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

    /** The closed notification cuts its text, which could hide the grading, so the hadith is only in the open one. */
    private fun addHadith(builder: NotificationCompat.Builder, hadith: Hadith) {
        val source = context.getString(R.string.hadith_source, hadith.attribution, hadith.grade)
        builder.setContentText(context.getString(R.string.duha_virtue))
            .setStyle(NotificationCompat.BigTextStyle().bigText("${hadith.text}\n\n$source"))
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
