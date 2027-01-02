package com.youssef.qurb.quran

import org.junit.Assert.assertEquals
import org.junit.Test

class BookmarkTest {
    private fun place(ayah: Int) = ReadingPlace(Riwayah.HAFS, AyahRef(2, ayah))

    private val red = Bookmark(place(1), BookmarkColor.RED)
    private val blue = Bookmark(place(2), BookmarkColor.BLUE)

    @Test
    fun `saved bookmarks are read back unchanged`() =
        assertEquals(listOf(red, blue), bookmarksFromText(bookmarksToText(listOf(red, blue))))

    @Test
    fun `nothing saved is no bookmarks`() = assertEquals(emptyList<Bookmark>(), bookmarksFromText(null))

    @Test
    fun `no bookmarks are saved as no bookmarks`() =
        assertEquals(emptyList<Bookmark>(), bookmarksFromText(bookmarksToText(emptyList())))

    @Test
    fun `one that cannot be read does not lose the others`() =
        assertEquals(listOf(blue), bookmarksFromText("HAFS|2|1|PINK," + bookmarksToText(listOf(blue))))

    @Test
    fun `a new one comes first`() = assertEquals(listOf(blue, red), listOf(red).with(blue))

    @Test
    fun `another colour takes the place of the first`() {
        val green = red.copy(color = BookmarkColor.GREEN)
        assertEquals(listOf(green, blue), listOf(blue, red).with(green))
    }

    @Test
    fun `a removed one is gone`() = assertEquals(listOf(blue), listOf(red, blue).without(red.place))
}
