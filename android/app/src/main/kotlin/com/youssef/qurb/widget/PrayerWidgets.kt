package com.youssef.qurb.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Path
import android.util.SizeF
import android.view.View.MeasureSpec
import android.widget.FrameLayout
import android.widget.RemoteViews
import androidx.core.graphics.createBitmap
import com.youssef.qurb.MainActivity
import com.youssef.qurb.R
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.schedule.PrayerRefresher
import com.youssef.qurb.schedule.RefreshReceiver
import java.io.ByteArrayOutputStream
import java.time.Instant

data class PlacedWidget(val id: Int, val kind: WidgetKind, val size: SizeF)

/** Fills every placed widget. [PrayerRefresher] calls it on every update. */
object PrayerWidgets {
    @Volatile
    private var pickerFilled = false

    fun placed(context: Context): List<PlacedWidget> {
        val manager = AppWidgetManager.getInstance(context)
        return WidgetKind.entries.flatMap { kind ->
            manager.getAppWidgetIds(ComponentName(context, kind.provider)).map { id ->
                PlacedWidget(id, kind, sizeOf(manager, id) ?: kind.defaultSize)
            }
        }
    }

    /** [prayers] is null while the place is unknown. */
    fun show(context: Context, prayers: PrayerViews?, now: Instant) {
        val store = QurbStore(context)
        updateAll(context) {
            viewsOf(context, prayers, it, store.widgetSettings(it.id, it.kind), now)
                ?: RemoteViews(context.packageName, R.layout.widget_no_place)
        }
        if (prayers != null) fillPicker(context, prayers)
    }

    /** Null when [widget] needs a place and none is known. */
    private fun viewsOf(
        context: Context,
        prayers: PrayerViews?,
        widget: PlacedWidget,
        settings: WidgetSettings,
        now: Instant,
    ): RemoteViews? = when (widget.kind) {
        WidgetKind.AYAH -> AyahViews(context, prayers?.shown, now)
            .of(widget.size, settings, QurbStore(context).ayahTaps(widget.id))
        WidgetKind.DHIKR -> DhikrViews(context, prayers?.shown, now)
            .of(widget.size, settings, QurbStore(context).ayahTaps(widget.id))
        else -> prayers?.of(widget.kind, widget.size, settings)
    }

    /** The widget as the phone would draw it with [settings], as a PNG. Null as in [viewsOf]. */
    fun picture(
        context: Context,
        prayers: PrayerViews?,
        widget: PlacedWidget,
        settings: WidgetSettings,
        now: Instant,
    ): ByteArray? {
        val views = viewsOf(context, prayers, widget, settings, now) ?: return null
        val density = context.resources.displayMetrics.density
        val width = (widget.size.width * density).toInt()
        val height = (widget.size.height * density).toInt()
        val view = views.apply(context, FrameLayout(context))
        view.measure(
            MeasureSpec.makeMeasureSpec(width, MeasureSpec.EXACTLY),
            MeasureSpec.makeMeasureSpec(height, MeasureSpec.EXACTLY),
        )
        view.layout(0, 0, width, height)
        val bitmap = createBitmap(width, height)
        val canvas = Canvas(bitmap)
        // Drawing to a picture ignores the outline of the view, so the corners are cut here.
        val radius = minOf(settings.cornerRadius * density, width / 2f, height / 2f)
        canvas.clipPath(
            Path().apply {
                addRoundRect(
                    0f, 0f, width.toFloat(), height.toFloat(), radius, radius, Path.Direction.CW,
                )
            },
        )
        view.draw(canvas)
        return ByteArrayOutputStream()
            .also { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
            .toByteArray()
    }

    private fun updateAll(context: Context, build: (PlacedWidget) -> RemoteViews) {
        val manager = AppWidgetManager.getInstance(context)
        for (widget in placed(context)) {
            val views = build(widget)
            val onTap = if (widget.kind.isText) {
                RefreshReceiver.nextAyahIntent(context, widget.id)
            } else {
                MainActivity.openIntent(context)
            }
            views.setOnClickPendingIntent(android.R.id.background, onTap)
            manager.updateAppWidget(widget.id, views)
        }
    }

    /** The phone's widget list shows these instead of the app icon. Android limits how often. */
    private fun fillPicker(context: Context, views: PrayerViews) {
        if (pickerFilled) return
        pickerFilled = true
        val manager = AppWidgetManager.getInstance(context)
        for (kind in WidgetKind.entries) {
            manager.setWidgetPreview(
                ComponentName(context, kind.provider),
                AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN,
                views.of(kind, kind.defaultSize, kind.defaults),
            )
        }
    }

    /** The size in portrait. */
    private fun sizeOf(manager: AppWidgetManager, id: Int): SizeF? {
        val options = manager.getAppWidgetOptions(id)
        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        return if (width > 0 && height > 0) SizeF(width.toFloat(), height.toFloat()) else null
    }
}
