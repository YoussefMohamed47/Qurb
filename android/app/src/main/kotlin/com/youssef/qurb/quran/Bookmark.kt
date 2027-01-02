package com.youssef.qurb.quran

enum class BookmarkColor { RED, YELLOW, GREEN, BLUE }

/** An ayah that the user marked in the Mushaf. */
data class Bookmark(val place: ReadingPlace, val color: BookmarkColor)

/** Such as `HAFS|2|255|RED`, with a comma between two. */
fun bookmarksToText(bookmarks: List<Bookmark>): String =
    bookmarks.joinToString(",") { "${it.place.toText()}|${it.color.name}" }

/** One that cannot be read is left out, and the others stay. */
fun bookmarksFromText(text: String?): List<Bookmark> = text.orEmpty().split(',').mapNotNull { item ->
    val place = ReadingPlace.fromText(item.substringBeforeLast('|')) ?: return@mapNotNull null
    val color = BookmarkColor.entries.find { it.name == item.substringAfterLast('|') }
    color?.let { Bookmark(place, it) }
}

/** [bookmark] first, in place of the one that its ayah had. */
fun List<Bookmark>.with(bookmark: Bookmark): List<Bookmark> = listOf(bookmark) + without(bookmark.place)

fun List<Bookmark>.without(place: ReadingPlace): List<Bookmark> = filterNot { it.place == place }
