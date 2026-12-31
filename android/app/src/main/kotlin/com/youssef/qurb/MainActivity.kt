package com.youssef.qurb

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import com.youssef.qurb.channel.AdhanChannel
import com.youssef.qurb.channel.AdhkarChannel
import com.youssef.qurb.channel.NowBarChannel
import com.youssef.qurb.channel.WidgetChannel
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.location.LocationUpdater
import com.youssef.qurb.location.LocationWorker
import com.youssef.qurb.schedule.PrayerRefresher
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var channel: NowBarChannel? = null
    private var widgets: WidgetChannel? = null
    private var adhkar: AdhkarChannel? = null
    private var adhan: AdhanChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = NowBarChannel(this, flutterEngine.dartExecutor.binaryMessenger).also { it.attach() }
        widgets = WidgetChannel(this, flutterEngine.dartExecutor.binaryMessenger).also { it.attach() }
        adhkar = AdhkarChannel(this, flutterEngine.dartExecutor.binaryMessenger).also { it.attach() }
        adhan = AdhanChannel(this, flutterEngine.dartExecutor.binaryMessenger).also { it.attach() }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.detach()
        channel = null
        widgets?.detach()
        widgets = null
        adhkar?.detach()
        adhkar = null
        adhan?.detach()
        adhan = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Also runs after a permission dialog closes, so a new permission takes effect at once. */
    override fun onResume() {
        super.onResume()
        PrayerRefresher.refresh(this)
        LocationWorker.schedule(this)
        if (QurbStore(this).location == null && LocationUpdater.hasPermission(this)) {
            LocationWorker.checkNow(this)
        }
    }

    companion object {
        /** Opens the app from the notification or a widget. */
        fun openIntent(context: Context): PendingIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}
