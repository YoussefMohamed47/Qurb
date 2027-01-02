package com.youssef.qurb.notice

import android.app.PendingIntent
import android.content.ClipData
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import androidx.core.content.FileProvider
import com.youssef.qurb.R
import java.io.File

/** The phone's own list of apps to share [text] with. */
fun shareIntent(text: String): Intent = Intent.createChooser(
    Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text),
    null,
).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

/** The same list for a picture, with a [text] under it if there is one. [png] is kept in the cache, which Android empties when it needs the space. */
fun shareImageIntent(context: Context, name: String, png: ByteArray, text: String?): Intent {
    val file = File(context.cacheDir, "shared/$name.png")
    file.parentFile!!.mkdirs()
    file.writeBytes(png)
    val uri = FileProvider.getUriForFile(context, "${context.packageName}.files", file)
    val send = Intent(Intent.ACTION_SEND).setType("image/png").putExtra(Intent.EXTRA_STREAM, uri)
        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    if (text != null) send.putExtra(Intent.EXTRA_TEXT, text)
    // The list shows the picture itself only when it is in the clip data.
    send.clipData = ClipData.newRawUri(null, uri)
    return Intent.createChooser(send, null)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_GRANT_READ_URI_PERMISSION)
}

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
