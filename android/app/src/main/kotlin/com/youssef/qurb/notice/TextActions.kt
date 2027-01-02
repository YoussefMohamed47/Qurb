package com.youssef.qurb.notice

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import com.youssef.qurb.R

/** The phone's own list of apps to share [text] with. */
fun shareIntent(text: String): Intent = Intent.createChooser(
    Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text),
    null,
).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

/** The buttons "نسخ" and "مشاركة". [text] must already hold its source and grading. */
fun NotificationCompat.Builder.addTextActions(
    context: Context,
    notificationId: Int,
    text: String,
): NotificationCompat.Builder {
    val share = PendingIntent.getActivity(
        context,
        notificationId,
        shareIntent(text),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )
    return addAction(0, context.getString(R.string.copy), CopyReceiver.intent(context, notificationId, text))
        .addAction(0, context.getString(R.string.share), share)
}
