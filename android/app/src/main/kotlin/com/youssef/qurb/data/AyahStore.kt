package com.youssef.qurb.data

import android.content.Context
import android.util.Log
import com.youssef.qurb.quran.Passage
import com.youssef.qurb.quran.passagesOf
import com.youssef.qurb.quran.readAyat
import com.youssef.qurb.quran.readJoined

/** The whole Quran, read once from the files inside the app. */
object AyahStore {
    /** Flutter packs its assets as plain files, so they load without starting its engine. */
    private const val FOLDER = "flutter_assets/assets/quran/"

    private var passages: List<Passage>? = null

    /** Null when the files cannot be read. */
    @Synchronized
    fun all(context: Context): List<Passage>? = try {
        passages ?: passagesOf(
            readAyat(
                context.assets.open(FOLDER + "quran-uthmani.txt"),
                context.assets.open(FOLDER + "quran-data.xml"),
            ),
            readJoined(context.assets.open(FOLDER + "joined_ayat.txt")),
        ).also { passages = it }
    } catch (error: Exception) {
        Log.e("AyahStore", "The Quran files cannot be read", error)
        null
    }
}
