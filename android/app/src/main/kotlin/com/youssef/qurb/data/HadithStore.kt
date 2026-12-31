package com.youssef.qurb.data

import android.content.Context
import android.util.Log
import com.youssef.qurb.adhan.Hadith
import com.youssef.qurb.adhan.VirtueHadith
import org.json.JSONObject

/** The texts about the virtue of the prayers, from the files inside the app. A list is empty when its file cannot be read. */
object HadithStore {
    /** Flutter packs its assets as plain files, so they load without starting its engine. */
    private const val FOLDER = "flutter_assets/assets/hadith/"

    fun duha(context: Context): List<Hadith> = read(context, "duha.json", ::hadith)

    fun virtue(context: Context): List<VirtueHadith> = read(context, "virtue.json") { item ->
        val prayers = item.getJSONArray("prayers")
        VirtueHadith(hadith(item), (0 until prayers.length()).map(prayers::getString).toSet())
    }

    private fun hadith(item: JSONObject) =
        Hadith(item.getString("hadeeth"), item.getString("attribution"), item.getString("grade"))

    private fun <T> read(context: Context, name: String, parse: (JSONObject) -> T): List<T> = try {
        val text = context.assets.open(FOLDER + name).use { it.readBytes().decodeToString() }
        val hadiths = JSONObject(text).getJSONArray("hadiths")
        (0 until hadiths.length()).map(hadiths::getJSONObject).map(parse)
    } catch (error: Exception) {
        Log.e("HadithStore", "$name cannot be read", error)
        emptyList()
    }
}
