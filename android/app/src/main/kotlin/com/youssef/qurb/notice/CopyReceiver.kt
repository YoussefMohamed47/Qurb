package com.youssef.qurb.notice

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent

/** Copies the text of a notification without opening the app. Android itself shows that it was copied. */
class CopyReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val text = intent.getStringExtra(EXTRA_TEXT) ?: return
        context.getSystemService(ClipboardManager::class.java)
            .setPrimaryClip(ClipData.newPlainText(null, text))
    }

    companion object {
        private const val EXTRA_TEXT = "text"

        /** Each notification has its own [notificationId], so one never copies the text of another. */
        fun intent(context: Context, notificationId: Int, text: String): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                notificationId,
                Intent(context, CopyReceiver::class.java).putExtra(EXTRA_TEXT, text),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
    }
}
