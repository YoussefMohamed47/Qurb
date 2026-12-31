package com.youssef.qurb.adhkar

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent

/** Copies a dhikr from its notification without opening the app. Android itself shows that it was copied. */
class CopyReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val text = intent.getStringExtra(EXTRA_TEXT) ?: return
        context.getSystemService(ClipboardManager::class.java)
            .setPrimaryClip(ClipData.newPlainText(null, text))
    }

    companion object {
        private const val EXTRA_TEXT = "text"

        /** There is one dhikr notification at a time, so a new one replaces the text of the last one. */
        fun intent(context: Context, text: String): PendingIntent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, CopyReceiver::class.java).putExtra(EXTRA_TEXT, text),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}
