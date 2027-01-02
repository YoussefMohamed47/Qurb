package com.youssef.qurb.channel

import android.content.Context
import com.youssef.qurb.adhan.Hadith
import com.youssef.qurb.adhan.withSource
import com.youssef.qurb.notice.shareIntent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** The bridge for the page of one hadith. It holds no logic of its own. */
class HadithChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "qurb/hadith")

    /** The hadith of the notification that was tapped, until Flutter takes it. */
    private var requested: Hadith? = null

    fun attach() = channel.setMethodCallHandler(this)

    fun detach() = channel.setMethodCallHandler(null)

    fun open(hadith: Hadith) {
        requested = hadith
        channel.invokeMethod("requested", null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "takeRequest" -> {
                    result.success(
                        requested?.let {
                            mapOf(
                                "text" to it.text,
                                "attribution" to it.attribution,
                                "grade" to it.grade,
                                "withSource" to withSource(context, it),
                            )
                        },
                    )
                    requested = null
                }
                "share" -> {
                    context.startActivity(shareIntent(call.arguments as String))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("hadith", error.javaClass.simpleName, null)
        }
    }
}
