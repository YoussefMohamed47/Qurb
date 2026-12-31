package com.youssef.qurb.location

private const val GOVERNORATE = "محافظة "

/**
 * The area and its city, such as "المعادي، القاهرة". In Egypt the city comes from the governorate,
 * because the geocoder may give the name of a district as the locality. Null if nothing is known.
 */
fun areaNameOf(
    subLocality: String?,
    locality: String?,
    subAdminArea: String?,
    adminArea: String?,
): String? {
    val city = adminArea?.removePrefix(GOVERNORATE)?.takeIf { it.isNotBlank() }
    val area = listOf(locality, subLocality, subAdminArea)
        .firstOrNull { !it.isNullOrBlank() && it != city }
    return listOfNotNull(area, city).joinToString("، ").ifEmpty { null }
}
