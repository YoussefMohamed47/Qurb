package com.youssef.qurb.location

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Address
import android.location.Geocoder
import android.location.Location
import android.location.LocationManager
import android.os.CancellationSignal
import android.os.SystemClock
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.schedule.PrayerRefresher
import java.time.Duration
import java.util.Locale
import java.util.concurrent.CompletableFuture
import java.util.concurrent.TimeUnit

/** Blocking calls: never use them on the main thread. */
class LocationUpdater(private val context: Context) {
    private val store = QurbStore(context)

    /** Saves the place if it moved, and updates the Now Bar. False if no place was found. */
    fun update(): Boolean = synchronized(LOCK) {
        val point = findPlace()
        if (point != null) {
            store.locationCheckedAt = System.currentTimeMillis()
            if (isMeaningfulMove(store.location, point)) store.saveLocation(point)
        }
        PrayerRefresher.refresh(context)
        point != null
    }

    fun updateAreaName() = synchronized(LOCK) {
        if (store.areaNamePending) {
            store.location?.let(::areaNameOf)?.let {
                store.saveAreaName(it)
                // The widgets show the area name.
                PrayerRefresher.refresh(context)
            }
        }
    }

    /**
     * With approximate location, Android gives an app a new reading only once every 10 minutes, and
     * a request in between ends with nothing. So the last known place comes first.
     */
    @SuppressLint("MissingPermission") // Checked on the first line.
    private fun findPlace(): GeoPoint? {
        if (!hasPermission(context)) return null
        val manager = context.getSystemService(LocationManager::class.java)
        val known = manager.allProviders.mapNotNull(manager::getLastKnownLocation).map(::toFix)
        return newestFix(known, FRESH)
            ?: currentPlace(manager)
            ?: newestFix(known, OLDEST_USABLE)
    }

    @SuppressLint("MissingPermission")
    private fun currentPlace(manager: LocationManager): GeoPoint? {
        val provider = listOf(LocationManager.FUSED_PROVIDER, LocationManager.NETWORK_PROVIDER)
            .firstOrNull { manager.hasProvider(it) && manager.isProviderEnabled(it) } ?: return null
        val cancel = CancellationSignal()
        val answer = CompletableFuture<Location?>()
        return try {
            manager.getCurrentLocation(provider, cancel, Runnable::run) { answer.complete(it) }
            answer.get(LOCATION_TIMEOUT_SECONDS, TimeUnit.SECONDS)?.let { toFix(it).point }
        } catch (_: Exception) {
            cancel.cancel()
            null
        }
    }

    private fun toFix(location: Location) = Fix(
        GeoPoint(location.latitude, location.longitude),
        Duration.ofNanos(SystemClock.elapsedRealtimeNanos() - location.elapsedRealtimeNanos),
    )

    /** Null without internet: the last name stays, and the next check tries again. */
    private fun areaNameOf(point: GeoPoint): String? {
        if (!Geocoder.isPresent()) return null
        val answer = CompletableFuture<List<Address>>()
        return try {
            Geocoder(context, Locale.forLanguageTag("ar")).getFromLocation(
                point.latitude,
                point.longitude,
                1,
                object : Geocoder.GeocodeListener {
                    override fun onGeocode(addresses: MutableList<Address>) {
                        answer.complete(addresses)
                    }

                    override fun onError(errorMessage: String?) {
                        answer.complete(emptyList())
                    }
                },
            )
            answer.get(GEOCODER_TIMEOUT_SECONDS, TimeUnit.SECONDS).firstOrNull()
                ?.let { areaNameOf(it.subLocality, it.locality, it.subAdminArea, it.adminArea) }
        } catch (_: Exception) {
            null
        }
    }

    companion object {
        private val LOCK = Any()
        private val FRESH: Duration = Duration.ofMinutes(30)
        private val OLDEST_USABLE: Duration = Duration.ofHours(24)
        private const val LOCATION_TIMEOUT_SECONDS = 20L
        private const val GEOCODER_TIMEOUT_SECONDS = 15L

        fun hasPermission(context: Context): Boolean =
            context.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) ==
                PackageManager.PERMISSION_GRANTED
    }
}
