package com.youssef.qurb.data

import android.content.Context
import android.util.Log
import com.youssef.qurb.adhan.Hadith
import org.json.JSONObject

/** The texts about the virtue of the Duha prayer, from the file inside the app. */
object HadithStore {
    /** Flutter packs its assets as plain files, so they load without starting its engine. */
    private const val DUHA = "flutter_assets/assets/hadith/duha.json"

    /** Empty when the file cannot be read. */
    fun duha(context: Context): List<Hadith> = try {
        val text = context.assets.open(DUHA).use { it.readBytes().decodeToString() }
        val hadiths = JSONObject(text).getJSONArray("hadiths")
        (0 until hadiths.length()).map(hadiths::getJSONObject).map {
            Hadith(it.getString("hadeeth"), it.getString("attribution"), it.getString("grade"))
        }
    } catch (error: Exception) {
        Log.e("HadithStore", "The Duha texts cannot be read", error)
        emptyList()
    }
}
