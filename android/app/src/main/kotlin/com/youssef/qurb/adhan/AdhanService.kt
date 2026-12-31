package com.youssef.qurb.adhan

import android.app.Notification
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.media.AudioManager
import android.os.IBinder
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerTime
import java.time.Instant

/**
 * Plays one adhan and ends. The system's own notification sound stops as soon as the shade is opened or
 * a volume key is pressed. See docs/ADHAN_PLAN.md.
 */
class AdhanService : Service() {
    private lateinit var player: AdhanPlayer

    /** What plays now. */
    private var current: Pair<PrayerTime, Voice>? = null

    private val onRingerMode = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val mode = getSystemService(AudioManager::class.java).ringerMode
            if (mode != AudioManager.RINGER_MODE_NORMAL) finish()
        }
    }

    override fun onCreate() {
        super.onCreate()
        player = AdhanPlayer(this, ::finish)
        registerReceiver(
            onRingerMode,
            IntentFilter(AudioManager.RINGER_MODE_CHANGED_ACTION),
            RECEIVER_NOT_EXPORTED,
        )
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // The stop button and a swipe end the sound, and the notification goes with the service.
        if (intent?.action == ACTION_PLAY) play(intent) else stopSelf()
        // An adhan that the system killed must not start again later.
        return START_NOT_STICKY
    }

    private fun play(intent: Intent) {
        val adhan = PrayerTime(
            Prayer.valueOf(intent.getStringExtra(EXTRA_PRAYER)!!),
            Instant.ofEpochMilli(intent.getLongExtra(EXTRA_AT, 0)),
        )
        val voice = Voice.valueOf(intent.getStringExtra(EXTRA_VOICE)!!)
        current = adhan to voice
        show(AdhanNotifier(this).playing(adhan, voice))
        if (!player.play(voice)) finish()
    }

    private fun show(notification: Notification) = startForeground(
        AdhanNotifier.NOTIFICATION_ID,
        notification,
        ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
    )

    /** The adhan ended by itself, by a call or by the ringer mode. Its notification stays, without the button. */
    private fun finish() {
        val (adhan, voice) = current ?: return stopSelf()
        current = null
        // Changed before it is detached: Android posts the service's last notification again.
        show(AdhanNotifier(this).silent(adhan, voice))
        stopForeground(STOP_FOREGROUND_DETACH)
        stopSelf()
    }

    override fun onDestroy() {
        unregisterReceiver(onRingerMode)
        player.stop()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val ACTION_STOP = "com.youssef.qurb.STOP_ADHAN"
        private const val ACTION_PLAY = "com.youssef.qurb.PLAY_ADHAN"
        private const val EXTRA_PRAYER = "prayer"
        private const val EXTRA_AT = "at"
        private const val EXTRA_VOICE = "voice"

        fun playIntent(context: Context, adhan: PrayerTime, voice: Voice): Intent =
            Intent(context, AdhanService::class.java)
                .setAction(ACTION_PLAY)
                .putExtra(EXTRA_PRAYER, adhan.prayer.name)
                .putExtra(EXTRA_AT, adhan.at.toEpochMilli())
                .putExtra(EXTRA_VOICE, voice.name)

        fun stopIntent(context: Context): PendingIntent = PendingIntent.getService(
            context,
            0,
            Intent(context, AdhanService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
