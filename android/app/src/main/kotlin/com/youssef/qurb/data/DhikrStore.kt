package com.youssef.qurb.data

import android.content.Context
import android.util.Log
import com.youssef.qurb.adhkar.Dhikr
import com.youssef.qurb.adhkar.Grading
import com.youssef.qurb.adhkar.Quote
import com.youssef.qurb.adhkar.shownText
import com.youssef.qurb.quran.AyahRef
import org.json.JSONArray
import org.json.JSONObject

/** The established adhkar of the open chapters of Hisn al-Muslim, read once from the files inside the app. */
object DhikrStore {
    /** Flutter packs its assets as plain files, so they load without starting its engine. */
    private const val FOLDER = "flutter_assets/assets/adhkar/"

    private var adhkar: List<Dhikr>? = null

    /** Null when the files cannot be read. */
    @Synchronized
    fun all(context: Context): List<Dhikr>? = try {
        adhkar ?: read(context).also { adhkar = it }
    } catch (error: Exception) {
        Log.e("DhikrStore", "The adhkar files cannot be read", error)
        null
    }

    private fun read(context: Context): List<Dhikr> {
        val ayat = checkNotNull(AyahStore.all(context)) { "No Quran text" }
            .flatMap { it.ayat }.associate { it.ref to it.text }
        val open = JSONArray(asset(context, "reviewed.json")).let { ids ->
            (0 until ids.length()).map(ids::getInt).toSet()
        }
        return JSONObject(asset(context, "hisn.json")).getJSONArray("chapters").objects()
            .filter { it.getInt("id") in open }
            .flatMap { chapter -> chapter.getJSONArray("adhkar").objects().mapNotNull { dhikrOf(chapter, it, ayat) } }
            .also { check(it.isNotEmpty()) { "No open chapter" } }
    }

    /** Null when neither its footnote nor Dorar establishes it. */
    private fun dhikrOf(chapter: JSONObject, dhikr: JSONObject, ayat: Map<AyahRef, String>): Dhikr? {
        val grading = when (dhikr.getString("grading")) {
            "sahihayn" -> Grading.SAHIHAYN
            "graded" -> Grading.GRADED
            "dorar" -> Grading.DORAR
            else -> return null
        }
        val quotes = dhikr.optJSONArray("quran")?.objects().orEmpty().map {
            Quote(
                it.getInt("surah"),
                it.getInt("from"),
                it.getInt("to"),
                it.optJSONArray("words")?.let { words -> words.getInt(0)..words.getInt(1) },
            )
        }
        return Dhikr(
            dhikr.getInt("id"),
            chapter.getInt("id"),
            chapter.getString("title"),
            shownText(dhikr.getString("text"), quotes, ayat),
            grading,
        )
    }

    private fun asset(context: Context, name: String): String =
        context.assets.open(FOLDER + name).use { it.readBytes().decodeToString() }

    private fun JSONArray.objects(): List<JSONObject> = (0 until length()).map(::getJSONObject)
}
