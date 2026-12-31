package com.youssef.qurb.data

import android.content.Context
import android.util.Log
import com.youssef.qurb.quran.ALL_AYAT
import com.youssef.qurb.quran.Ayah
import com.youssef.qurb.quran.AyahRef
import com.youssef.qurb.quran.readAyat

/** The ayat of the list, read once from the Tanzil files inside the app. */
object AyahStore {
    /** Flutter packs its assets as plain files, so they load without starting its engine. */
    private const val FOLDER = "flutter_assets/assets/quran/"

    private var ayat: Map<AyahRef, Ayah>? = null

    /** Null when the files cannot be read. */
    @Synchronized
    fun find(context: Context, ref: AyahRef): Ayah? = try {
        val all = ayat ?: readAyat(
            context.assets.open(FOLDER + "quran-uthmani.txt"),
            context.assets.open(FOLDER + "quran-data.xml"),
            ALL_AYAT,
        ).also { ayat = it }
        all[ref]
    } catch (error: Exception) {
        Log.e("AyahStore", "The Quran files cannot be read", error)
        null
    }
}
