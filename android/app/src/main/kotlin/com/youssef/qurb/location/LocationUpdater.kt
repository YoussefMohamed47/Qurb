package com.youssef.qurb.location

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Address
import android.location.Geocoder
import android.location.Location
import android.location.LocationManager
import android.location.LocationRequest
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

    /** Saves the place if it moved, and updates the Now Bar. */
    fun update() = synchronized(LOCK) { update(findPlace(), isAsked = false) }

    /**
     * The user asked: saves the place even if it is near the old one, and looks its name up again.
     * It can take [LOCATION_TIMEOUT_SECONDS] and [GEOCODER_TIMEOUT_SECONDS] together.
     */
    fun check(): LocationCheck = synchronized(LOCK) {
        val from = store.location
        val oldName = store.areaName
        val to = findPlace(newFirst = hasPrecisePermission(context))
        update(to, isAsked = true)
        if (to == null) return LocationCheck.MISSING
        updateAreaName()
        locationCheckOf(from, to, oldName, store.areaName.takeUnless { store.areaNamePending })
    }

    private fun update(point: GeoPoint?, isAsked: Boolean) {
        if (point != null) {
            val isPrecise = hasPrecisePermission(context)
            store.locationCheckedAt = System.currentTimeMillis()
            // The first precise place replaces an approximate one, however near it is.
            val isFirstPrecise = isPrecise && !store.isLocationPrecise
            if (isAsked || isFirstPrecise || isMeaningfulMove(store.location, point)) {
                store.saveLocation(point, isPrecise)
            }
        }
        PrayerRefresher.refresh(context)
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
     * a request in between ends with nothing. So the last known place comes first, unless
     * [newFirst] is set.
     */
    @SuppressLint("MissingPermission") // Checked on the first line.
    private fun findPlace(newFirst: Boolean = false): GeoPoint? {
        if (!hasPermission(context)) return null
        val manager = context.getSystemService(LocationManager::class.java)
        val known = manager.allProviders.mapNotNull(manager::getLastKnownLocation).map(::toFix)
        val recent = newestFix(known, FRESH)
        return (if (newFirst) null else recent)
            ?: currentPlace(manager)
            ?: recent
            ?: newestFix(known, OLDEST_USABLE)
    }

    @SuppressLint("MissingPermission")
    private fun currentPlace(manager: LocationManager): GeoPoint? {
        val provider = listOf(LocationManager.FUSED_PROVIDER, LocationManager.NETWORK_PROVIDER)
            .firstOrNull { manager.hasProvider(it) && manager.isProviderEnabled(it) } ?: return null
        val cancel = CancellationSignal()
        val answer = CompletableFuture<Location?>()
        return try {
            // Low power: Wi-Fi and cell towers, no GPS.
            val request = LocationRequest.Builder(0)
                .setQuality(LocationRequest.QUALITY_LOW_POWER)
                .build()
            manager.getCurrentLocation(provider, request, cancel, Runnable::run) { answer.complete(it) }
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
            isGranted(context, Manifest.permission.ACCESS_COARSE_LOCATION)

        /** Without it Android gives the middle of a 2 km square, which may be in another area. */
        fun hasPrecisePermission(context: Context): Boolean =
            isGranted(context, Manifest.permission.ACCESS_FINE_LOCATION)

        private fun isGranted(context: Context, permission: String): Boolean =
            context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED
    }
}
