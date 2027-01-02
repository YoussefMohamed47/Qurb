package com.youssef.qurb.channel

import android.content.Context
import com.youssef.qurb.adhan.AdhanPlayer
import com.youssef.qurb.adhan.Voice
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.prayer.ExtraTime
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.schedule.PrayerRefresher
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** The bridge for the adhan settings. It holds no logic of its own. */
class AdhanChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "qurb/adhan")
    private val store = QurbStore(context)
    private val player = AdhanPlayer(context) { channel.invokeMethod("previewEnded", null) }

    fun attach() = channel.setMethodCallHandler(this)

    fun detach() {
        player.stop()
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getSettings" -> result.success(settings())
                "setOff" -> {
                    store.adhanOff = prayers(call)
                    result.success(null)
                }
                "setVirtueOff" -> {
                    store.virtueOff = prayers(call)
                    result.success(null)
                }
                "setExtraOff" -> {
                    store.extraNoticeOff =
                        (call.arguments as List<*>).map { ExtraTime.valueOf(it as String) }.toSet()
                    // The next alarm may have to come earlier now.
                    PrayerRefresher.refresh(context)
                    result.success(null)
                }
                "setVoice" -> {
                    // No voice means random.
                    store.saveAdhanVoice(
                        isFajr = call.argument<Boolean>("isFajr")!!,
                        voice = call.argument<String>("voice")?.let(Voice::valueOf),
                    )
                    result.success(null)
                }
                "preview" -> result.success(player.play(Voice.valueOf(call.arguments as String)))
                "stopPreview" -> {
                    player.stop()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("adhan", error.javaClass.simpleName, null)
        }
    }

    private fun prayers(call: MethodCall): Set<Prayer> =
        (call.arguments as List<*>).map { Prayer.valueOf(it as String) }.toSet()

    private fun settings(): Map<String, Any?> = mapOf(
        "off" to store.adhanOff.map { it.name },
        "virtueOff" to store.virtueOff.map { it.name },
        "extraOff" to store.extraNoticeOff.map { it.name },
        "voice" to store.adhanVoice(isFajr = false)?.name,
        "fajrVoice" to store.adhanVoice(isFajr = true)?.name,
        "voices" to AdhanPlayer.availableVoices(context).map {
            mapOf("id" to it.name, "name" to it.arabicName, "isFajr" to it.isFajr)
        },
    )
}
