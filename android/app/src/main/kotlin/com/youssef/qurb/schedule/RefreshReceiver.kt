package com.youssef.qurb.schedule

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.youssef.qurb.data.QurbStore

class RefreshReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_ALARM, ACTION_PROGRESS, Intent.ACTION_MY_PACKAGE_REPLACED -> PrayerRefresher.refresh(context)
            ACTION_NEXT_AYAH -> {
                QurbStore(context).addAyahTap(intent.getIntExtra(EXTRA_WIDGET, 0))
                // This also starts the 5 minutes again, so the new text does not change right after the tap.
                PrayerRefresher.refresh(context)
            }
            ACTION_DISMISSED -> PrayerRefresher.hideUntilNextAdhan(context)
            // Android does not let the adhan play from the boot message.
            Intent.ACTION_BOOT_COMPLETED -> PrayerRefresher.showAgain(context, withAdhanSound = false)
            // A saved "hidden until" time means nothing after the clock itself changes.
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> PrayerRefresher.showAgain(context)
        }
    }

    companion object {
        private const val ACTION_ALARM = "com.youssef.qurb.ALARM"
        private const val ACTION_PROGRESS = "com.youssef.qurb.PROGRESS"
        private const val ACTION_DISMISSED = "com.youssef.qurb.DISMISSED"
        private const val ACTION_NEXT_AYAH = "com.youssef.qurb.NEXT_AYAH"
        private const val EXTRA_WIDGET = "widget"

        fun alarmIntent(context: Context): PendingIntent = pending(context, ACTION_ALARM)

        fun progressIntent(context: Context): PendingIntent = pending(context, ACTION_PROGRESS)

        fun dismissedIntent(context: Context): PendingIntent = pending(context, ACTION_DISMISSED)

        /** A tap on the ayah or dhikr widget [id]. Each widget has its own intent. */
        fun nextAyahIntent(context: Context, id: Int): PendingIntent =
            pending(context, ACTION_NEXT_AYAH, id)

        private fun pending(context: Context, action: String, widget: Int = 0): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                widget,
                Intent(context, RefreshReceiver::class.java)
                    .setAction(action)
                    .putExtra(EXTRA_WIDGET, widget),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
    }
}
