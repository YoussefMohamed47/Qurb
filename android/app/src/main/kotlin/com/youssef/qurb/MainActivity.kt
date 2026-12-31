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
        // Reopened from the recent apps, Android hands over the old intent again.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0) openReading(intent)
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

    /** The app was already open. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        openReading(intent)
    }

    private fun openReading(intent: Intent) {
        val reading = intent.getStringExtra(EXTRA_READING) ?: return
        // Used once: a rebuilt activity gets the same intent.
        intent.removeExtra(EXTRA_READING)
        adhkar?.open(reading)
    }

    /** Also runs after a permission dialog closes, so a new permission takes effect at once. */
    override fun onResume() {
        super.onResume()
        PrayerRefresher.refresh(this)
        LocationWorker.schedule(this)
        val store = QurbStore(this)
        val isFirstPlace = store.location == null && LocationUpdater.hasPermission(this)
        val isFirstPrecise =
            !store.isLocationPrecise && LocationUpdater.hasPrecisePermission(this)
        if (isFirstPlace || isFirstPrecise) LocationWorker.checkNow(this)
    }

    companion object {
        private const val EXTRA_READING = "reading"

        /**
         * Opens the app from a notification or a widget. [reading] is a chapter of the adhkar, as in
         * `Reading.key` in Dart. Android tells two intents apart by their action, not by their extras.
         */
        fun openIntent(context: Context, reading: String? = null): PendingIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).apply {
                if (reading != null) {
                    action = "com.youssef.qurb.READ_$reading"
                    putExtra(EXTRA_READING, reading)
                }
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}
