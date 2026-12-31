package com.youssef.qurb.adhan

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.media.AudioManager
import androidx.core.app.NotificationCompat
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.data.HadithStore
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import com.youssef.qurb.prayer.prayerName
import java.time.ZoneId
import kotlin.random.Random

/** The notification itself never has a sound: [AdhanService] plays the adhan. */
class AdhanNotifier(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)

    /** With [withSound] false the notification comes alone. */
    fun announce(adhan: PrayerTime, withSound: Boolean = true) {
        if (!manager.areNotificationsEnabled()) return
        val voice = voiceFor(
            adhan.prayer,
            QurbStore(context).adhanVoice(isFajr = adhan.prayer == Prayer.FAJR),
            AdhanPlayer.availableVoices(context),
            Random.Default,
        )
        if (withSound && voice != null && isSoundOn()) {
            try {
                context.startForegroundService(AdhanService.playIntent(context, adhan, voice))
                return
            } catch (_: IllegalStateException) {
                // Android refuses the service in the background when no exact alarm woke the app.
            }
        }
        manager.notify(NOTIFICATION_ID, builder(adhan, null).build())
    }

    /** The notification after [voice] has ended. */
    fun silent(adhan: PrayerTime, voice: Voice): Notification = builder(adhan, voice).build()

    /** The notification of the adhan while it plays. */
    fun playing(adhan: PrayerTime, voice: Voice): Notification {
        val stop = AdhanService.stopIntent(context)
        return builder(adhan, voice)
            .addAction(0, context.getString(R.string.adhan_silence), stop)
            .setDeleteIntent(stop)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    /** The adhan plays as alarm sound, which the phone lets through on silent, so this decides instead. */
    private fun isSoundOn(): Boolean =
        context.getSystemService(AudioManager::class.java).ringerMode == AudioManager.RINGER_MODE_NORMAL &&
            manager.currentInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_ALL

    private fun builder(adhan: PrayerTime, voice: Voice?): NotificationCompat.Builder {
        createChannel()
        val zone = ZoneId.systemDefault()
        val name = prayerName(adhan.prayer, adhan.at, zone)
        val voiceLine = voice?.let { context.getString(R.string.adhan_voice, it.arabicName) }
        val virtue = virtueOf(adhan, zone, HadithStore.virtue(context))
        // The closed notification cuts its text, which could hide the grading, so it only tells of the hadith.
        val closed = listOfNotNull(voiceLine, virtue?.let { context.getString(R.string.prayer_virtue) })
        return NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_now_bar)
            .setContentTitle(context.getString(R.string.adhan_now, name))
            .setContentText(closed.joinToString("، ").ifEmpty { null })
            .setStyle(virtue?.let { NotificationCompat.BigTextStyle().bigText(openText(voiceLine, it)) })
            .setWhen(adhan.at.toEpochMilli())
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(MainActivity.openIntent(context))
            .setAutoCancel(true)
    }

    private fun openText(voiceLine: String?, hadith: Hadith): String {
        val source = context.getString(R.string.hadith_source, hadith.attribution, hadith.grade)
        return listOfNotNull(voiceLine, hadith.text, source).joinToString("\n\n")
    }

    private fun createChannel() {
        // The first test build had a channel for each recording, inside this group.
        manager.deleteNotificationChannelGroup("adhan")
        val channel = NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.adhan_channel),
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            setSound(null, null)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    companion object {
        const val NOTIFICATION_ID = 2
        private const val CHANNEL_ID = "adhan_notification"
    }
}
