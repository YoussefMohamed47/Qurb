package com.youssef.qurb.data

import android.content.Context
import android.content.SharedPreferences
import androidx.core.content.edit
import com.batoulapps.adhan2.CalculationMethod
import com.youssef.qurb.adhkar.AdhkarProgress
import com.youssef.qurb.location.GeoPoint
import com.youssef.qurb.prayer.DatePart
import com.youssef.qurb.prayer.MAX_HIJRI_ADJUSTMENT
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerCalculator
import com.youssef.qurb.widget.WidgetKind
import com.youssef.qurb.widget.WidgetSettings
import java.time.Instant
import java.time.LocalDate

/** Everything the Now Bar needs while Flutter is not running. */
class QurbStore(context: Context) {
    val preferences: SharedPreferences =
        context.applicationContext.getSharedPreferences("qurb", Context.MODE_PRIVATE)

    val location: GeoPoint?
        get() {
            val latitude = preferences.getString(LATITUDE, null)?.toDoubleOrNull() ?: return null
            val longitude = preferences.getString(LONGITUDE, null)?.toDoubleOrNull() ?: return null
            return GeoPoint(latitude, longitude)
        }

    /** The area name belongs to an older place until [areaNamePending] is false. */
    fun saveLocation(point: GeoPoint) = preferences.edit {
        putString(LATITUDE, point.latitude.toString())
        putString(LONGITUDE, point.longitude.toString())
        putBoolean(AREA_PENDING, true)
    }

    val areaName: String? get() = preferences.getString(AREA_NAME, null)
    val areaNamePending: Boolean get() = preferences.getBoolean(AREA_PENDING, true)

    fun saveAreaName(name: String) = preferences.edit {
        putString(AREA_NAME, name)
        putBoolean(AREA_PENDING, false)
    }

    var locationCheckedAt: Long
        get() = preferences.getLong(LOCATION_CHECKED_AT, 0)
        set(value) = preferences.edit { putLong(LOCATION_CHECKED_AT, value) }

    var method: CalculationMethod
        get() = CalculationMethod.entries.find { it.name == preferences.getString(METHOD, null) }
            ?: CalculationMethod.EGYPTIAN
        set(value) = preferences.edit { putString(METHOD, value.name) }

    fun offset(prayer: Prayer): Int = preferences.getInt(OFFSET + prayer.name, 0)

    fun saveOffset(prayer: Prayer, minutes: Int) = preferences.edit {
        putInt(OFFSET + prayer.name, minutes.coerceIn(-MAX_OFFSET, MAX_OFFSET))
    }

    /** Days added to the calculated Hijri date. */
    var hijriAdjustment: Int
        get() = preferences.getInt(HIJRI_ADJUSTMENT, 0)
        set(value) = preferences.edit {
            putInt(HIJRI_ADJUSTMENT, value.coerceIn(-MAX_HIJRI_ADJUSTMENT, MAX_HIJRI_ADJUSTMENT))
        }

    /** The parts of the date that the app's home screen leaves out. Each widget has its own. */
    var hiddenDateParts: Set<DatePart>
        get() = preferences.getString(HIDDEN_DATE_PARTS, "")!!.split(",")
            .mapNotNull { name -> DatePart.entries.find { it.name == name } }.toSet()
        set(value) = preferences.edit {
            putString(HIDDEN_DATE_PARTS, value.joinToString(",") { it.name })
        }

    /** Set when the user swipes the notification away: it stays hidden until the next adhan. */
    var hiddenUntil: Instant
        get() = Instant.ofEpochMilli(preferences.getLong(HIDDEN_UNTIL, 0))
        set(value) = preferences.edit { putLong(HIDDEN_UNTIL, value.toEpochMilli()) }

    fun widgetSettings(id: Int, kind: WidgetKind): WidgetSettings =
        preferences.getString(WIDGET + id, null)
            ?.let { WidgetSettings.fromText(it, kind.defaults) }
            ?: kind.defaults

    fun saveWidgetSettings(id: Int, settings: WidgetSettings) =
        preferences.edit { putString(WIDGET + id, settings.toText()) }

    /** How often the user tapped the ayah widget [id] for another ayah. */
    fun ayahTaps(id: Int): Int = preferences.getInt(AYAH_TAPS + id, 0)

    fun addAyahTap(id: Int) = preferences.edit { putInt(AYAH_TAPS + id, ayahTaps(id) + 1) }

    fun removeWidget(id: Int) = preferences.edit {
        remove(WIDGET + id)
        remove(AYAH_TAPS + id)
    }

    fun adhkarProgress(today: LocalDate): AdhkarProgress =
        AdhkarProgress.fromText(preferences.getString(ADHKAR_PROGRESS, null), today)

    fun saveAdhkarProgress(progress: AdhkarProgress) =
        preferences.edit { putString(ADHKAR_PROGRESS, progress.toText()) }

    fun wasRequested(permission: String): Boolean =
        preferences.getBoolean(REQUESTED + permission, false)

    fun markRequested(permission: String) =
        preferences.edit { putBoolean(REQUESTED + permission, true) }

    fun calculator(): PrayerCalculator? = location?.let { point ->
        PrayerCalculator(
            point.latitude,
            point.longitude,
            method,
            Prayer.entries.associateWith(::offset),
        )
    }

    private companion object {
        const val MAX_OFFSET = 30
        const val LATITUDE = "latitude"
        const val LONGITUDE = "longitude"
        const val AREA_NAME = "area_name"
        // A new key, so a name saved before the city was added is looked up again once.
        const val AREA_PENDING = "area_and_city_pending"
        const val LOCATION_CHECKED_AT = "location_checked_at"
        const val METHOD = "method"
        const val OFFSET = "offset_"
        const val HIJRI_ADJUSTMENT = "hijri_adjustment"
        const val HIDDEN_DATE_PARTS = "hidden_date_parts"
        const val HIDDEN_UNTIL = "hidden_until"
        const val WIDGET = "widget_"
        const val AYAH_TAPS = "ayah_taps_"
        const val ADHKAR_PROGRESS = "adhkar_progress"
        const val REQUESTED = "requested_"
    }
}
