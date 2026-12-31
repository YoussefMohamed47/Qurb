package com.youssef.qurb.location

import java.time.Duration
import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.pow
import kotlin.math.sin
import kotlin.math.sqrt

/** The prayer times change by seconds only, but the area may have another name. */
const val MEANINGFUL_MOVE_KM = 1.0

private const val EARTH_RADIUS_KM = 6371.0

data class GeoPoint(val latitude: Double, val longitude: Double) {
    fun distanceKmTo(other: GeoPoint): Double {
        val fromLat = Math.toRadians(latitude)
        val toLat = Math.toRadians(other.latitude)
        val halfLat = (toLat - fromLat) / 2
        val halfLng = Math.toRadians(other.longitude - longitude) / 2
        val a = sin(halfLat).pow(2) + cos(fromLat) * cos(toLat) * sin(halfLng).pow(2)
        return 2 * EARTH_RADIUS_KM * asin(sqrt(a))
    }
}

fun isMeaningfulMove(from: GeoPoint?, to: GeoPoint): Boolean =
    from == null || from.distanceKmTo(to) >= MEANINGFUL_MOVE_KM

/** A place the phone already knows, and how long ago it was there. */
data class Fix(val point: GeoPoint, val age: Duration)

fun newestFix(fixes: List<Fix>, maxAge: Duration): GeoPoint? =
    fixes.filter { it.age <= maxAge }.minByOrNull { it.age }?.point
