package com.youssef.qurb.nowbar

import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.IBinder
import android.util.Log
import com.youssef.qurb.schedule.PrayerRefresher

/**
 * Keeps the app alive to hear the screen go on and off, with the Now Bar's own notification. See
 * docs/adr/0005-now-bar-fills-the-whole-card.md.
 */
class NowBarService : Service() {
    private val onScreen = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) =
            NowBarNotifier(applicationContext).screenChanged(isOn = intent.action == Intent.ACTION_SCREEN_ON)
    }

    override fun onCreate() {
        super.onCreate()
        val actions = IntentFilter(Intent.ACTION_SCREEN_ON).apply { addAction(Intent.ACTION_SCREEN_OFF) }
        registerReceiver(onScreen, actions, RECEIVER_NOT_EXPORTED)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // After Android ends the app, it starts the service again in a new process with nothing posted.
        if (NowBarNotifier.shown == null) PrayerRefresher.refresh(applicationContext)
        val notification = NowBarNotifier.shown
        if (notification == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            startForeground(
                NowBarNotifier.NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
            isRunning = true
        } catch (error: RuntimeException) {
            Log.w("Qurb", "The Now Bar service failed: ${error.javaClass.simpleName}")
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    override fun onDestroy() {
        isRunning = false
        unregisterReceiver(onScreen)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        var isRunning = false
            private set

        /** Android can refuse this in the background. Then the plain card stays until the next refresh. */
        fun start(context: Context) {
            if (isRunning) return
            try {
                context.startForegroundService(Intent(context, NowBarService::class.java))
            } catch (error: IllegalStateException) {
                Log.w("Qurb", "The Now Bar service did not start: ${error.javaClass.simpleName}")
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, NowBarService::class.java))
        }
    }
}
