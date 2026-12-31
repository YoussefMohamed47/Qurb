package com.youssef.qurb.channel

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.Uri
import android.os.PowerManager
import android.provider.Settings
import com.batoulapps.adhan2.CalculationMethod
import com.youssef.qurb.adhkar.HourlyNotifier
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.location.LocationUpdater
import com.youssef.qurb.nowbar.NowBarNotifier
import com.youssef.qurb.prayer.DatePart
import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerState
import com.youssef.qurb.prayer.datePartsOf
import com.youssef.qurb.prayer.extraItemsAt
import com.youssef.qurb.prayer.isJumuah
import com.youssef.qurb.schedule.PrayerRefresher
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.ZoneId
import kotlin.concurrent.thread

/** The bridge to Flutter. It holds no logic of its own. */
class NowBarChannel(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "qurb/now_bar")
    private val store = QurbStore(activity)

    // Kept in a field: SharedPreferences holds its listeners weakly.
    private val onChange = SharedPreferences.OnSharedPreferenceChangeListener { _, _ ->
        channel.invokeMethod("changed", null)
    }

    fun attach() {
        channel.setMethodCallHandler(this)
        store.preferences.registerOnSharedPreferenceChangeListener(onChange)
    }

    fun detach() {
        channel.setMethodCallHandler(null)
        store.preferences.unregisterOnSharedPreferenceChangeListener(onChange)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getStatus" -> result.success(status())
                "showAgain" -> {
                    PrayerRefresher.showAgain(activity)
                    result.success(null)
                }
                "setMethod" -> {
                    store.method = CalculationMethod.valueOf(call.arguments as String)
                    PrayerRefresher.refresh(activity)
                    result.success(null)
                }
                "setOffset" -> {
                    store.saveOffset(
                        Prayer.valueOf(call.argument<String>("prayer")!!),
                        call.argument<Int>("minutes")!!,
                    )
                    PrayerRefresher.refresh(activity)
                    result.success(null)
                }
                "setHijriAdjustment" -> {
                    store.hijriAdjustment = call.arguments as Int
                    PrayerRefresher.refresh(activity)
                    result.success(null)
                }
                "setHiddenDateParts" -> {
                    store.hiddenDateParts =
                        (call.arguments as List<*>).map { DatePart.valueOf(it as String) }.toSet()
                    result.success(null)
                }
                "setHomeExtraTimes" -> {
                    store.homeExtraTimes = extraTimes(call)
                    result.success(null)
                }
                "setNowBarExtraTimes" -> {
                    store.nowBarExtraTimes = extraTimes(call)
                    PrayerRefresher.refresh(activity)
                    result.success(null)
                }
                "setHourlyDhikr" -> {
                    store.isHourlyDhikrOn = call.arguments as Boolean
                    if (!store.isHourlyDhikrOn) HourlyNotifier(activity).cancel()
                    // The next alarm may have to come earlier now.
                    PrayerRefresher.refresh(activity)
                    result.success(null)
                }
                "checkLocation" -> checkLocation(result)
                "request" -> {
                    request(call.arguments as String)
                    result.success(null)
                }
                "openQuranSource" -> result.success(openQuranSource())
                "openPromotionSettings" -> result.success(openPromotionSettings())
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("now_bar", error.javaClass.simpleName, null)
        }
    }

    /** Answers after the area name was looked up, to say what really changed. */
    private fun checkLocation(result: MethodChannel.Result) {
        val updater = LocationUpdater(activity.applicationContext)
        thread {
            val check = runCatching { updater.check() }
            activity.runOnUiThread {
                check.fold({ result.success(it.name) }) {
                    result.error("now_bar", it.javaClass.simpleName, null)
                }
            }
        }
    }

    private fun request(what: String) {
        when (what) {
            "notifications" -> ask(Manifest.permission.POST_NOTIFICATIONS)
            // Android asks for the precise location only together with the approximate one.
            "location", "preciseLocation" -> ask(
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION,
            )
            "backgroundLocation" -> ask(Manifest.permission.ACCESS_BACKGROUND_LOCATION)
            "locationService" -> open(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
            "battery" -> askBatteryExemption()
            else -> throw IllegalArgumentException(what)
        }
    }

    /** After a second refusal Android shows no dialog, so the app's settings page opens instead. */
    private fun ask(permission: String, vararg others: String) {
        val blocked = store.wasRequested(permission) &&
            !activity.shouldShowRequestPermissionRationale(permission)
        if (blocked) {
            open(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, packageUri())
        } else {
            store.markRequested(permission)
            activity.requestPermissions(arrayOf(permission, *others), 0)
        }
    }

    @SuppressLint("BatteryLife") // A personal app that must keep the Now Bar visible.
    private fun askBatteryExemption() =
        open(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, packageUri())

    private fun openPromotionSettings(): Boolean = tryToOpen(
        Intent(Settings.ACTION_APP_NOTIFICATION_PROMOTION_SETTINGS)
            .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName),
    )

    /** Tanzil's terms ask for a link to its site. */
    private fun openQuranSource(): Boolean =
        tryToOpen(Intent(Intent.ACTION_VIEW, Uri.parse("https://tanzil.net")))

    /** False when the phone has no screen for [intent]. */
    private fun tryToOpen(intent: Intent): Boolean = try {
        activity.startActivity(intent)
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    private fun open(action: String, data: Uri? = null) =
        activity.startActivity(Intent(action, data))

    private fun packageUri(): Uri = Uri.fromParts("package", activity.packageName, null)

    private fun status(): Map<String, Any?> {
        val notifications = activity.getSystemService(NotificationManager::class.java)
        val posted = NowBarNotifier(activity).posted()
        val now = Instant.now()
        val zone = ZoneId.systemDefault()
        val strip = PrayerRefresher.currentStrip(activity, now)
        return mapOf(
            "areaName" to store.areaName,
            "hasLocation" to (store.location != null),
            "strip" to strip.map {
                mapOf(
                    "prayer" to it.prayer.name,
                    "isJumuah" to isJumuah(it.prayer, it.at, zone),
                    "at" to it.at.toEpochMilli(),
                    "progress" to it.progress,
                )
            },
            "extraTimes" to extraItemsAt(
                now,
                strip,
                PrayerRefresher.extraTimes(activity, strip),
                store.homeExtraTimes,
            ).map {
                mapOf(
                    "extra" to it.extra.name,
                    "at" to it.at.toEpochMilli(),
                    "progress" to it.progress,
                )
            },
            "homeExtraTimes" to store.homeExtraTimes.map { it.name },
            "nowBarExtraTimes" to store.nowBarExtraTimes.map { it.name },
            "isHourlyDhikrOn" to store.isHourlyDhikrOn,
            "date" to datePartsOf(
                now.atZone(zone).toLocalDate(),
                store.hijriAdjustment,
            ).mapKeys { it.key.name },
            "hiddenDateParts" to store.hiddenDateParts.map { it.name },
            "hijriAdjustment" to store.hijriAdjustment,
            "state" to PrayerRefresher.currentState(activity, now)?.let { stateMap(it, zone) },
            "method" to store.method.name,
            // OTHER has no angles of its own.
            "methods" to CalculationMethod.entries.filter { it != CalculationMethod.OTHER }.map { it.name },
            "offsets" to Prayer.entries.associate { it.name to store.offset(it) },
            "canPostPromoted" to notifications.canPostPromotedNotifications(),
            "isPosted" to (posted != null),
            "hasPromotable" to (posted?.hasPromotableCharacteristics() == true),
            "isPromoted" to
                (posted != null && posted.flags and Notification.FLAG_PROMOTED_ONGOING != 0),
            "notificationsAllowed" to notifications.areNotificationsEnabled(),
            "locationAllowed" to LocationUpdater.hasPermission(activity),
            "preciseLocationAllowed" to LocationUpdater.hasPrecisePermission(activity),
            "backgroundLocationAllowed" to
                (activity.checkSelfPermission(Manifest.permission.ACCESS_BACKGROUND_LOCATION) ==
                    PackageManager.PERMISSION_GRANTED),
            "locationServiceOn" to
                activity.getSystemService(LocationManager::class.java).isLocationEnabled,
            "batteryExempt" to activity.getSystemService(PowerManager::class.java)
                .isIgnoringBatteryOptimizations(activity.packageName),
            "exactAlarmsAllowed" to
                activity.getSystemService(AlarmManager::class.java).canScheduleExactAlarms(),
        )
    }

    private fun extraTimes(call: MethodCall): Set<ExtraTime> =
        (call.arguments as List<*>).map { ExtraTime.valueOf(it as String) }.toSet()

    private fun stateMap(state: PrayerState, zone: ZoneId): Map<String, Any?> = mapOf(
        "isJumuah" to isJumuah(state.shown.prayer, state.shown.at, zone),
        "isNextJumuah" to isJumuah(state.next.prayer, state.next.at, zone),
        "current" to (state as? PrayerState.AdhanNow)?.current?.prayer?.name,
        "next" to state.next.prayer.name,
        "nextAt" to state.next.at.toEpochMilli(),
        "changesAt" to state.changesAt.toEpochMilli(),
    )
}
