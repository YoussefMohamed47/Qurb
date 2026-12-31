package com.youssef.qurb.location

/** How a search that the user asked for ended. [UNNAMED]: the place is saved, its name is not known. */
enum class LocationCheck { UPDATED, UNCHANGED, UNNAMED, MISSING }

/** [newName] is null when the name of [to] could not be looked up. */
fun locationCheckOf(
    from: GeoPoint?,
    to: GeoPoint,
    oldName: String?,
    newName: String?,
): LocationCheck = when {
    newName == null -> LocationCheck.UNNAMED
    newName != oldName || isMeaningfulMove(from, to) -> LocationCheck.UPDATED
    else -> LocationCheck.UNCHANGED
}
