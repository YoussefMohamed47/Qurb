package com.youssef.qurb.channel

import android.content.Context
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.schedule.PrayerRefresher
import com.youssef.qurb.widget.PrayerWidgets
import com.youssef.qurb.widget.WidgetSettings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** The bridge for the widget settings screen. It holds no logic of its own. */
class WidgetChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "qurb/widgets")
    private val store = QurbStore(context)

    fun attach() = channel.setMethodCallHandler(this)

    fun detach() = channel.setMethodCallHandler(null)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getWidgets" -> result.success(widgets())
                "getPicture" -> result.success(picture(call))
                "save" -> {
                    val widget = widget(call)
                    store.saveWidgetSettings(widget.id, settings(call))
                    PrayerRefresher.refresh(context)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("widgets", error.javaClass.simpleName, null)
        }
    }

    private fun widgets(): List<Map<String, Any>> = PrayerWidgets.placed(context).map {
        mapOf(
            "id" to it.id,
            "kind" to it.kind.name,
            "elements" to it.kind.elements.map { element -> element.name },
            "settings" to store.widgetSettings(it.id, it.kind).toMap(),
        )
    }

    /** Null while the place is unknown: there is nothing to draw yet. */
    private fun picture(call: MethodCall): ByteArray? =
        PrayerRefresher.currentViews(context)
            ?.let { PrayerWidgets.picture(context, it, widget(call), settings(call)) }

    private fun widget(call: MethodCall) =
        PrayerWidgets.placed(context).first { it.id == call.argument<Int>("id") }

    private fun settings(call: MethodCall): WidgetSettings = WidgetSettings.fromMap(
        call.argument<Map<String, String>>("settings")!!,
        widget(call).kind.defaults,
    )
}
