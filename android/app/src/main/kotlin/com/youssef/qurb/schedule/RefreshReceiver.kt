package com.youssef.qurb.schedule

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class RefreshReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_ALARM, ACTION_PROGRESS, Intent.ACTION_MY_PACKAGE_REPLACED -> PrayerRefresher.refresh(context)
            ACTION_DISMISSED -> PrayerRefresher.hideUntilNextAdhan(context)
            // A saved "hidden until" time means nothing after the clock itself changes.
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> PrayerRefresher.showAgain(context)
        }
    }

    companion object {
        private const val ACTION_ALARM = "com.youssef.qurb.ALARM"
        private const val ACTION_PROGRESS = "com.youssef.qurb.PROGRESS"
        private const val ACTION_DISMISSED = "com.youssef.qurb.DISMISSED"

        fun alarmIntent(context: Context): PendingIntent = pending(context, ACTION_ALARM)

        fun progressIntent(context: Context): PendingIntent = pending(context, ACTION_PROGRESS)

        fun dismissedIntent(context: Context): PendingIntent = pending(context, ACTION_DISMISSED)

        private fun pending(context: Context, action: String): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, RefreshReceiver::class.java).setAction(action),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
    }
}
