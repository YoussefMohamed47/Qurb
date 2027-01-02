package com.youssef.qurb.channel

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.youssef.qurb.data.AyahStore
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.notice.shareImageIntent
import com.youssef.qurb.notice.shareIntent
import com.youssef.qurb.prayer.isFridayMorning
import com.youssef.qurb.quran.AYAT_NOT_SHOWN
import com.youssef.qurb.quran.AyahRef
import com.youssef.qurb.quran.Bookmark
import com.youssef.qurb.quran.BookmarkColor
import com.youssef.qurb.quran.ReadingPlace
import com.youssef.qurb.quran.Riwayah
import com.youssef.qurb.quran.with
import com.youssef.qurb.quran.without
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.ZoneId
import kotlin.concurrent.thread

/** The bridge for the Quran screens. It holds no logic of its own. */
class QuranChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "qurb/quran")
    private val store = QurbStore(context)

    fun attach() = channel.setMethodCallHandler(this)

    fun detach() = channel.setMethodCallHandler(null)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getPlace" -> result.success(
                    store.readingPlace?.let { mapOf("surah" to it.ayah.surah, "ayah" to it.ayah.ayah) },
                )
                "savePlace" -> {
                    store.readingPlace = placeOf(call)
                    result.success(null)
                }
                "getBookmarks" -> result.success(bookmarks())
                "saveBookmark" -> {
                    val color = BookmarkColor.valueOf(call.argument("color")!!)
                    store.bookmarks = store.bookmarks.with(Bookmark(placeOf(call), color))
                    result.success(bookmarks())
                }
                "removeBookmark" -> {
                    store.bookmarks = store.bookmarks.without(placeOf(call))
                    result.success(bookmarks())
                }
                "getAyat" -> thread {
                    val ayat = AyahStore.all(context)?.flatMap { it.ayat }
                        ?.map { listOf(it.ref.surah, it.ref.ayah, it.text, it.ref !in AYAT_NOT_SHOWN) }
                    Handler(Looper.getMainLooper()).post {
                        if (ayat == null) result.error("quran", "no_text", null) else result.success(ayat)
                    }
                }
                "isDark" -> result.success(store.mushafDark)
                "setDark" -> {
                    store.mushafDark = call.arguments as Boolean
                    result.success(null)
                }
                "sharePage" -> {
                    val name = "mushaf_${call.argument<Int>("page")!!}"
                    context.startActivity(
                        shareImageIntent(context, name, call.argument("png")!!, call.argument("text")),
                    )
                    result.success(null)
                }
                "isFridayMorning" -> {
                    val now = Instant.now()
                    val zone = ZoneId.systemDefault()
                    val times = store.calculator()?.timesAround(now, zone).orEmpty()
                    result.success(isFridayMorning(now, times, zone))
                }
                "getTafsir" -> result.success(store.tafsir)
                "setTafsir" -> {
                    store.tafsir = call.arguments as String
                    result.success(null)
                }
                "filesPath" -> result.success(context.filesDir.path)
                "shareText" -> {
                    context.startActivity(shareIntent(call.arguments as String))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("quran", error.javaClass.simpleName, null)
        }
    }

    private fun placeOf(call: MethodCall) =
        ReadingPlace(Riwayah.HAFS, AyahRef(call.argument("surah")!!, call.argument("ayah")!!))

    private fun bookmarks() = store.bookmarks.filter { it.place.riwayah == Riwayah.HAFS }.map {
        mapOf("surah" to it.place.ayah.surah, "ayah" to it.place.ayah.ayah, "color" to it.color.name)
    }
}
