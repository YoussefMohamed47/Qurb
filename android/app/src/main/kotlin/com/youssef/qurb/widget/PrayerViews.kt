package com.youssef.qurb.widget

import android.content.Context
import android.content.res.ColorStateList
import android.os.SystemClock
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import androidx.annotation.LayoutRes
import com.youssef.qurb.R
import com.youssef.qurb.data.QurbStore
import com.youssef.qurb.prayer.DatePart
import com.youssef.qurb.prayer.ExtraItem
import com.youssef.qurb.prayer.ExtraTimeAt
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.prayer.PrayerState
import com.youssef.qurb.prayer.StripItem
import com.youssef.qurb.prayer.clock
import com.youssef.qurb.prayer.datePartsOf
import com.youssef.qurb.prayer.extraItemsAt
import com.youssef.qurb.prayer.nearestExtra
import com.youssef.qurb.prayer.plain
import com.youssef.qurb.prayer.prayerName
import com.youssef.qurb.prayer.shortClock
import java.time.Instant
import java.time.ZoneId

/**
 * Draws one moment for the widgets and for the Now Bar. [extras] are sunrise and Duha of the day in [strip].
 * With [counting], only in the Now Bar, the name and the countdown are of one of them.
 */
class PrayerViews(
    private val context: Context,
    private val state: PrayerState,
    private val strip: List<StripItem>,
    private val extras: List<ExtraTimeAt>,
    private val now: Instant,
    private val counting: ExtraItem? = null,
) {
    private val art = PrayerArt(context)
    private val zone = ZoneId.systemDefault()
    val shown: Prayer = state.shown.prayer
    private val progress = counting?.progress ?: strip.first { it.prayer == shown }.progress
    private val name =
        counting?.extra?.arabicName ?: prayerName(shown, state.shown.at, zone)
    private val time = clock(counting?.at ?: state.shown.at, zone)

    /** The colour of the prayer on screen. */
    val color: Int = art.color(shown)

    fun of(kind: WidgetKind, size: SizeF, settings: WidgetSettings): RemoteViews = when (kind) {
        WidgetKind.FULL -> full(size, settings)
        WidgetKind.RING -> ring(size, settings)
        WidgetKind.PILL -> pill(size, settings)
        WidgetKind.LIST -> list(size, settings)
        WidgetKind.AYAH -> AyahViews(context, shown, now).of(size, settings)
        WidgetKind.DHIKR -> DhikrViews(context, shown, now).of(size, settings)
    }

    /** The name and the countdown on Samsung's own card, without a background. */
    fun nowBarPlain(size: SizeF, settings: WidgetSettings): RemoteViews =
        pill(size, settings.copy(style = WidgetStyle.TEXT)).apply {
            val padding = (NOW_BAR_PADDING * context.resources.displayMetrics.density).toInt()
            setViewPadding(R.id.content, padding, 0, padding, 0)
        }

    /** The closed Now Bar over the whole card, which fills from the right until the adhan. */
    fun nowBarFull(size: SizeF): RemoteViews =
        RemoteViews(context.packageName, R.layout.now_bar_full).apply {
            val fill = context.getColor(R.color.now_bar_fill)
            setImageViewBitmap(R.id.progress, art.fadingFill(fill, progress, size))
            val textColor = context.getColor(R.color.widget_text)
            setImageViewBitmap(R.id.title, art.title(name, WidgetFont.AMIRI, 30f, textColor))
            setContentDescription(R.id.title, name)
            setTextViewText(R.id.time, time)
            countdown(visible = true)
        }

    /** The chip in the status bar: the name with its countdown, on Samsung's own background. */
    fun chip(): RemoteViews = RemoteViews(context.packageName, R.layout.now_bar_chip).apply {
        setTextViewText(R.id.name, plain(name))
        countdown(visible = true)
    }

    private fun full(size: SizeF, settings: WidgetSettings): RemoteViews {
        val date = if (size.height < MIN_HEIGHT_WITH_DATE) "" else dateText(settings)
        val dateHeight = if (date.isEmpty()) 0f else DATE_HEIGHT
        return nextPrayer(
            WidgetKind.FULL, R.layout.widget_prayer, size, settings, 38f, 25f, dateHeight,
        ).apply {
            show(R.id.date, date.isNotEmpty())
            if (date.isNotEmpty()) {
                val sp = 15f * settings.fontPercent / 100
                setImageViewBitmap(R.id.date, art.line(date, settings.font, sp, settings.textColor))
                setContentDescription(R.id.date, date)
            }
            setTextViewText(R.id.area, QurbStore(context).areaName.orEmpty())
            styleText(R.id.area, 13f, settings)
            show(R.id.area, WidgetElement.AREA !in settings.hidden)
            show(R.id.strip, WidgetElement.PRAYERS !in settings.hidden)
            fillStrip(this, settings)
        }
    }

    /** One time of the day: a prayer, sunrise or Duha. */
    private class DayTime(val name: String, val at: Instant, val progress: Int, val isShown: Boolean)

    /** The five prayers, with the sunrise and Duha that [settings] chose in their place. */
    private fun dayTimes(settings: WidgetSettings): List<DayTime> {
        val prayers = strip.map {
            val isShown = counting == null && it.prayer == shown
            DayTime(prayerName(it.prayer, it.at, zone), it.at, it.progress, isShown)
        }
        val chosen = chosenExtras(settings).map {
            DayTime(it.extra.arabicName, it.at, it.progress, isShown = it.extra == counting?.extra)
        }
        return (prayers + chosen).sortedBy { it.at }
    }

    private fun chosenExtras(settings: WidgetSettings): List<ExtraItem> =
        extraItemsAt(now, strip, extras, settings.extraTimes)

    /** Puts the times of the day, each with its bar, in the `strip` of [views]. */
    fun fillStrip(views: RemoteViews, settings: WidgetSettings) {
        views.removeAllViews(R.id.strip)
        for (item in dayTimes(settings)) {
            val column = nameAndTime(R.layout.widget_prayer_item, item, 13f, settings)
            column.setProgressBar(R.id.bar, 100, item.progress, false)
            column.show(R.id.bar, WidgetElement.BARS !in settings.hidden)
            val color =
                if (item.isShown) context.getColor(R.color.sun) else settings.textColor
            column.setColorStateList(
                R.id.bar,
                "setProgressTintList",
                ColorStateList.valueOf(color),
            )
            views.addView(R.id.strip, column)
        }
    }

    private fun dateText(settings: WidgetSettings): String {
        val parts = datePartsOf(now.atZone(zone).toLocalDate(), QurbStore(context).hijriAdjustment)
        return parts.filterKeys { it.element !in settings.hidden }.values.joinToString("  |  ")
    }

    private val DatePart.element: WidgetElement
        get() = when (this) {
            DatePart.DAY -> WidgetElement.DAY
            DatePart.GREGORIAN -> WidgetElement.GREGORIAN
            DatePart.HIJRI -> WidgetElement.HIJRI
        }

    private fun ring(size: SizeF, settings: WidgetSettings) =
        nextPrayer(WidgetKind.RING, R.layout.widget_ring, size, settings, 34f, 20f).apply {
            setImageViewBitmap(R.id.progress, art.ring(progress, size))
            adhanTime(time, settings)
            val extra = nearestExtra(now, chosenExtras(settings))
            extraTimes(listOfNotNull(extra), 11f, settings)
        }

    private fun pill(size: SizeF, settings: WidgetSettings) =
        nextPrayer(WidgetKind.PILL, R.layout.widget_pill, size, settings, 34f, 20f).apply {
            val fill = if (settings.style == WidgetStyle.SKY) color else context.getColor(R.color.glass_row)
            setImageViewBitmap(R.id.progress, art.fill(fill, progress, size))
            show(R.id.progress, settings.style != WidgetStyle.TEXT)
            // Sunrise and Duha have no adhan.
            adhanTime(if (counting == null) context.getString(R.string.adhan_at, time) else time, settings)
            // The name and the countdown come first when the pill is narrow.
            val hasRoom = size.width >= MIN_PILL_WIDTH_WITH_EXTRAS * settings.fontPercent / 100
            extraTimes(if (hasRoom) chosenExtras(settings) else emptyList(), 12f, settings)
        }

    /** Sunrise and Duha in a small widget, each on its own line. */
    private fun RemoteViews.extraTimes(times: List<ExtraItem>, sp: Float, settings: WidgetSettings) {
        show(R.id.extras, times.isNotEmpty())
        val lines = times.map { "${it.extra.arabicName} ${shortClock(it.at, zone)}" }
        setTextViewText(R.id.extras, lines.joinToString("\n"))
        styleText(R.id.extras, sp, settings)
    }

    private fun list(size: SizeF, settings: WidgetSettings) =
        RemoteViews(context.packageName, R.layout.widget_list).apply {
            background(context, art, WidgetKind.LIST, shown, size, settings)
            removeAllViews(R.id.rows)
            for (item in dayTimes(settings)) {
                val row = nameAndTime(R.layout.widget_list_item, item, 15f, settings)
                if (item.isShown) {
                    row.setInt(R.id.row, "setBackgroundResource", R.drawable.widget_row)
                }
                addView(R.id.rows, row)
            }
        }

    /** The name with its countdown, or "حان الآن" during the adhan state. */
    private fun nextPrayer(
        kind: WidgetKind,
        @LayoutRes layout: Int,
        size: SizeF,
        settings: WidgetSettings,
        titleSp: Float,
        countdownSp: Float,
        extraGround: Float = 0f,
    ) = RemoteViews(context.packageName, layout).apply {
        background(context, art, kind, shown, size, settings, extraGround)
        val sp = titleSp * settings.fontPercent / 100
        setImageViewBitmap(R.id.title, art.title(name, settings.font, sp, settings.textColor))
        setContentDescription(R.id.title, name)
        show(R.id.title, WidgetElement.NAME !in settings.hidden)

        styleText(R.id.countdown, countdownSp, settings)
        styleText(R.id.adhan_now, countdownSp - 2, settings)
        countdown(visible = WidgetElement.COUNTDOWN !in settings.hidden)
    }

    private fun RemoteViews.countdown(visible: Boolean) {
        val isCounting = state is PrayerState.Countdown
        show(R.id.countdown, visible && isCounting)
        show(R.id.adhan_now, visible && !isCounting)
        val left = (counting?.at ?: state.next.at).toEpochMilli() - now.toEpochMilli()
        setChronometerCountDown(R.id.countdown, true)
        setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + left, null, isCounting)
    }

    private fun RemoteViews.adhanTime(text: String, settings: WidgetSettings) {
        setTextViewText(R.id.time, text)
        styleText(R.id.time, 13f, settings)
        show(R.id.time, WidgetElement.TIME !in settings.hidden)
    }

    private fun nameAndTime(
        @LayoutRes layout: Int,
        item: DayTime,
        sp: Float,
        settings: WidgetSettings,
    ) = RemoteViews(context.packageName, layout).apply {
        setTextViewText(R.id.name, plain(item.name))
        setTextViewText(R.id.time, shortClock(item.at, zone))
        styleText(R.id.name, sp, settings)
        styleText(R.id.time, sp, settings)
    }

    private fun RemoteViews.styleText(id: Int, sp: Float, settings: WidgetSettings) {
        setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, sp * settings.fontPercent / 100)
        setTextColor(id, settings.textColor)
    }

    private fun RemoteViews.show(id: Int, visible: Boolean) =
        setViewVisibility(id, if (visible) View.VISIBLE else View.GONE)

    private companion object {
        /** Also in `widget_prayer.xml`. */
        const val DATE_HEIGHT = 22f

        /** The space at both ends of the plain closed Now Bar, in dp. */
        const val NOW_BAR_PADDING = 4f

        /** The name, sunrise and Duha, and the countdown fit in this width with the normal font size. */
        const val MIN_PILL_WIDTH_WITH_EXTRAS = 300

        /** A lower widget has no room for the date under the five prayers. */
        const val MIN_HEIGHT_WITH_DATE = 150f
    }
}
