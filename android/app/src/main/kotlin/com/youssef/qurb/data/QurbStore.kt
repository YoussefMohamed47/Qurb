package com.youssef.qurb.data

import android.content.Context
import android.content.SharedPreferences
import androidx.core.content.edit
import com.batoulapps.adhan2.CalculationMethod
import com.youssef.qurb.adhan.Voice
import com.youssef.qurb.adhkar.AdhkarProgress
import com.youssef.qurb.location.GeoPoint
import com.youssef.qurb.prayer.DatePart
import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.ExtraTimeAt
import com.youssef.qurb.prayer.MAX_HIJRI_ADJUSTMENT
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerCalculator
import com.youssef.qurb.quran.Bookmark
import com.youssef.qurb.quran.ReadingPlace
import com.youssef.qurb.quran.bookmarksFromText
import com.youssef.qurb.quran.bookmarksToText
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
    fun saveLocation(point: GeoPoint, isPrecise: Boolean) = preferences.edit {
        putString(LATITUDE, point.latitude.toString())
        putString(LONGITUDE, point.longitude.toString())
        putBoolean(LOCATION_PRECISE, isPrecise)
        putBoolean(AREA_PENDING, true)
    }

    /** False for a place saved while only the approximate location was allowed. */
    val isLocationPrecise: Boolean get() = preferences.getBoolean(LOCATION_PRECISE, false)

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

    /** Sunrise and Duha on the app's home screen. None until the user chooses. */
    var homeExtraTimes: Set<ExtraTime>
        get() = extraTimes(HOME_EXTRA_TIMES)
        set(value) = saveExtraTimes(HOME_EXTRA_TIMES, value)

    /** Sunrise and Duha in the Now Bar, which then counts to them. None until the user chooses. */
    var nowBarExtraTimes: Set<ExtraTime>
        get() = extraTimes(NOW_BAR_EXTRA_TIMES)
        set(value) = saveExtraTimes(NOW_BAR_EXTRA_TIMES, value)

    private fun extraTimes(key: String): Set<ExtraTime> =
        preferences.getString(key, "")!!.split(",")
            .mapNotNull { name -> ExtraTime.entries.find { it.name == name } }.toSet()

    private fun saveExtraTimes(key: String, extras: Set<ExtraTime>) =
        preferences.edit { putString(key, extras.joinToString(",") { it.name }) }

    /** Set when the user swipes the notification away: it stays hidden until the next adhan. */
    var hiddenUntil: Instant
        get() = Instant.ofEpochMilli(preferences.getLong(HIDDEN_UNTIL, 0))
        set(value) = preferences.edit { putLong(HIDDEN_UNTIL, value.toEpochMilli()) }

    /** The time of the last adhan that was announced, so each one sounds once. */
    var lastAnnouncedAdhan: Instant
        get() = Instant.ofEpochMilli(preferences.getLong(LAST_ANNOUNCED_ADHAN, 0))
        set(value) = preferences.edit { putLong(LAST_ANNOUNCED_ADHAN, value.toEpochMilli()) }

    /** The prayers whose adhan the user switched off. */
    var adhanOff: Set<Prayer>
        get() = prayers(ADHAN_OFF)
        set(value) = savePrayers(ADHAN_OFF, value)

    /** The prayers whose hadith about the virtue of the prayer the user switched off. */
    var virtueOff: Set<Prayer>
        get() = prayers(VIRTUE_OFF)
        set(value) = savePrayers(VIRTUE_OFF, value)

    private fun prayers(key: String): Set<Prayer> =
        preferences.getString(key, "")!!.split(",")
            .mapNotNull { name -> Prayer.entries.find { it.name == name } }.toSet()

    private fun savePrayers(key: String, prayers: Set<Prayer>) =
        preferences.edit { putString(key, prayers.joinToString(",") { it.name }) }

    /** Which of sunrise and Duha the user switched the notification off for. */
    var extraNoticeOff: Set<ExtraTime>
        get() = extraTimes(EXTRA_NOTICE_OFF)
        set(value) = saveExtraTimes(EXTRA_NOTICE_OFF, value)

    /** The time of the last notification of [extra], so each one comes once. */
    fun lastExtraNotice(extra: ExtraTime): Instant =
        Instant.ofEpochMilli(preferences.getLong(LAST_EXTRA_NOTICE + extra.name, 0))

    fun saveLastExtraNotice(time: ExtraTimeAt) =
        preferences.edit { putLong(LAST_EXTRA_NOTICE + time.extra.name, time.at.toEpochMilli()) }

    /** The muezzin the user chose, for Fajr or for the other prayers. Null means random. */
    fun adhanVoice(isFajr: Boolean): Voice? {
        val default = if (isFajr) Voice.FAJR_ABDULBASIT else Voice.ABDULBASIT
        val name = preferences.getString(voiceKey(isFajr), default.name)
        return Voice.entries.find { it.name == name }
    }

    fun saveAdhanVoice(isFajr: Boolean, voice: Voice?) =
        preferences.edit { putString(voiceKey(isFajr), voice?.name ?: RANDOM_VOICE) }

    private fun voiceKey(isFajr: Boolean) = if (isFajr) ADHAN_FAJR_VOICE else ADHAN_VOICE

    fun widgetSettings(id: Int, kind: WidgetKind): WidgetSettings =
        preferences.getString(WIDGET + id, null)
            ?.let { WidgetSettings.fromText(it, kind.defaults) }
            ?: kind.defaults

    fun saveWidgetSettings(id: Int, settings: WidgetSettings) =
        preferences.edit { putString(WIDGET + id, settings.toText()) }

    /** How often the user tapped the ayah or dhikr widget [id] for another one. */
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

    /** Where the user stopped in the Mushaf. Null until a page was opened. */
    var readingPlace: ReadingPlace?
        get() = ReadingPlace.fromText(preferences.getString(READING_PLACE, null))
        set(value) = preferences.edit { putString(READING_PLACE, value?.toText()) }

    /** The marked ayat, the newest first. */
    var bookmarks: List<Bookmark>
        get() = bookmarksFromText(preferences.getString(BOOKMARKS, null))
        set(value) = preferences.edit { putString(BOOKMARKS, bookmarksToText(value)) }

    /** The page of the Mushaf is dark until the user chooses the light one. */
    var mushafDark: Boolean
        get() = preferences.getBoolean(MUSHAF_DARK, true)
        set(value) = preferences.edit { putBoolean(MUSHAF_DARK, value) }

    /** The name of the tafsir that the user chose last. Flutter knows what it means. */
    var tafsir: String?
        get() = preferences.getString(TAFSIR, null)
        set(value) = preferences.edit { putString(TAFSIR, value) }

    /** One dhikr every hour, until the user switches it off. */
    var isHourlyDhikrOn: Boolean
        get() = preferences.getBoolean(HOURLY_DHIKR, true)
        set(value) = preferences.edit { putBoolean(HOURLY_DHIKR, value) }

    /** The hour of the last dhikr, so each hour has one. */
    var lastDhikrHour: Instant
        get() = Instant.ofEpochMilli(preferences.getLong(LAST_DHIKR_HOUR, 0))
        set(value) = preferences.edit { putLong(LAST_DHIKR_HOUR, value.toEpochMilli()) }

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
        const val LOCATION_PRECISE = "location_precise"
        const val AREA_NAME = "area_name"
        // A new key, so a name saved before the city was added is looked up again once.
        const val AREA_PENDING = "area_and_city_pending"
        const val LOCATION_CHECKED_AT = "location_checked_at"
        const val METHOD = "method"
        const val OFFSET = "offset_"
        const val HIJRI_ADJUSTMENT = "hijri_adjustment"
        const val HIDDEN_DATE_PARTS = "hidden_date_parts"
        const val HOME_EXTRA_TIMES = "home_extra_times"
        const val NOW_BAR_EXTRA_TIMES = "now_bar_extra_times"
        const val HIDDEN_UNTIL = "hidden_until"
        const val LAST_ANNOUNCED_ADHAN = "last_announced_adhan"
        const val ADHAN_OFF = "adhan_off"
        const val VIRTUE_OFF = "virtue_off"
        const val EXTRA_NOTICE_OFF = "extra_notice_off"
        const val LAST_EXTRA_NOTICE = "last_extra_notice_"
        const val ADHAN_VOICE = "adhan_voice"
        const val ADHAN_FAJR_VOICE = "adhan_fajr_voice"
        const val RANDOM_VOICE = "RANDOM"
        const val WIDGET = "widget_"
        const val AYAH_TAPS = "ayah_taps_"
        const val ADHKAR_PROGRESS = "adhkar_progress"
        const val READING_PLACE = "reading_place"
        const val BOOKMARKS = "bookmarks"
        const val MUSHAF_DARK = "mushaf_dark"
        const val TAFSIR = "tafsir"
        const val HOURLY_DHIKR = "hourly_dhikr"
        const val LAST_DHIKR_HOUR = "last_dhikr_hour"
        const val REQUESTED = "requested_"
    }
}
