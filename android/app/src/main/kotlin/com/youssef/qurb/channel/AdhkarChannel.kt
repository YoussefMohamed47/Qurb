package com.youssef.qurb.channel

import android.content.Context
import com.youssef.qurb.data.QurbStore
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.LocalDate

/** The bridge for the adhkar screens. It holds no logic of its own. */
class AdhkarChannel(context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "qurb/adhkar")
    private val store = QurbStore(context)

    fun attach() = channel.setMethodCallHandler(this)

    fun detach() = channel.setMethodCallHandler(null)

    /** The chapter that a notification asked for, until Flutter takes it. */
    private var requested: String? = null

    fun open(reading: String) {
        requested = reading
        channel.invokeMethod("requested", null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getProgress" -> result.success(store.adhkarProgress(LocalDate.now()).done)
                "saveProgress" -> {
                    val progress = store.adhkarProgress(LocalDate.now())
                    store.saveAdhkarProgress(
                        progress.with(call.argument("key")!!, call.argument("done")!!),
                    )
                    result.success(null)
                }
                "takeRequest" -> {
                    result.success(requested)
                    requested = null
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("adhkar", error.javaClass.simpleName, null)
        }
    }
}
