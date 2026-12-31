package com.youssef.qurb.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Rect
import android.graphics.Typeface
import android.util.SizeF
import android.util.TypedValue
import androidx.annotation.ArrayRes
import androidx.core.graphics.createBitmap
import androidx.core.graphics.withScale
import com.youssef.qurb.R
import com.youssef.qurb.prayer.Prayer
import kotlin.math.ceil

/** The pictures of the widgets. A widget cannot load our fonts, so the lettering is a picture too. */
class PrayerArt(private val context: Context) {
    private val metrics = context.resources.displayMetrics

    /** The sky at the time of [prayer], over a skyline. [size] is in dp. */
    fun sky(prayer: Prayer, size: SizeF): Bitmap {
        val colors = context.resources.getIntArray(prayer.sky)
        val ground = colors.last()
        val bitmap = newBitmap(size.width * metrics.density, size.height * metrics.density)
        Canvas(bitmap).withScale(metrics.density, metrics.density) {
            val paint = Paint(Paint.ANTI_ALIAS_FLAG)
            val horizon = size.height - GROUND_HEIGHT
            val x = size.width * SUN_X
            val y = horizon - SUN_ABOVE_HORIZON
            drawColor(colors.first())
            RINGS.forEachIndexed { index, radius ->
                paint.color = colors[index + 1]
                drawCircle(x, y, radius, paint)
            }
            if (prayer == Prayer.ISHA) {
                paint.color = context.getColor(R.color.moon)
                drawPath(crescent(x, y), paint)
            } else {
                paint.color = context.getColor(R.color.sun)
                drawCircle(x, y, SUN_RADIUS, paint)
            }
            drawSkyline(this, size.width, horizon, ground)
            paint.color = ground
            drawRect(0f, horizon, size.width, size.height, paint)
        }
        return bitmap
    }

    /** The prayer name in Amiri. All names get the same height, so they share one baseline. */
    fun title(prayer: Prayer): Bitmap {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = amiri(context)
            textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, TITLE_SP, metrics)
            color = context.getColor(R.color.widget_text)
        }
        val all = Prayer.entries.map { boundsOf(it, paint) }
        val top = all.minOf { it.top } - EDGE
        val bottom = all.maxOf { it.bottom } + EDGE
        val own = boundsOf(prayer, paint)
        val bitmap = newBitmap(own.width() + 2f * EDGE, (bottom - top).toFloat())
        Canvas(bitmap).drawText(prayer.arabicName, EDGE - own.left.toFloat(), -top.toFloat(), paint)
        return bitmap
    }

    private fun boundsOf(prayer: Prayer, paint: Paint) = Rect().also {
        paint.getTextBounds(prayer.arabicName, 0, prayer.arabicName.length, it)
    }

    private fun crescent(x: Float, y: Float) = Path().apply {
        addCircle(x, y, SUN_RADIUS, Path.Direction.CW)
        val shadow = Path().apply { addCircle(x + 3.3f, y - 1f, 9.7f, Path.Direction.CW) }
        op(shadow, Path.Op.DIFFERENCE)
    }

    /** Repeats the drawing from the middle outwards until it covers the width. */
    private fun drawSkyline(canvas: Canvas, width: Float, horizon: Float, color: Int) {
        val skyline = context.getDrawable(R.drawable.skyline)!!.mutate()
        skyline.setTint(color)
        skyline.setBounds(0, 0, SKYLINE_WIDTH, SKYLINE_HEIGHT)
        val tile = SKYLINE_WIDTH * SKYLINE_SCALE
        var left = (width - tile) / 2
        while (left > 0) left -= tile
        while (left < width) {
            canvas.save()
            // One dp lower than the horizon, so no line of sky shows between them.
            canvas.translate(left, horizon + 1 - SKYLINE_HEIGHT * SKYLINE_SCALE)
            canvas.scale(SKYLINE_SCALE, SKYLINE_SCALE)
            skyline.draw(canvas)
            canvas.restore()
            left += tile
        }
    }

    private fun newBitmap(width: Float, height: Float): Bitmap =
        createBitmap(ceil(width).toInt(), ceil(height).toInt())
            .apply { density = metrics.densityDpi }

    @get:ArrayRes
    private val Prayer.sky: Int
        get() = when (this) {
            Prayer.FAJR -> R.array.sky_fajr
            Prayer.DHUHR -> R.array.sky_dhuhr
            Prayer.ASR -> R.array.sky_asr
            Prayer.MAGHRIB -> R.array.sky_maghrib
            Prayer.ISHA -> R.array.sky_isha
        }

    private companion object {
        /** Dark ground behind the five prayers. */
        const val GROUND_HEIGHT = 72f
        const val SUN_ABOVE_HORIZON = 52f
        const val SUN_X = 0.525f
        const val SUN_RADIUS = 12f
        val RINGS = listOf(126f, 94f, 63f, 35f)
        const val SKYLINE_WIDTH = 390
        const val SKYLINE_HEIGHT = 158
        const val SKYLINE_SCALE = 0.42f
        const val TITLE_SP = 38f

        /** Pixels around the lettering, for its smooth edges. */
        const val EDGE = 2

        /** Flutter packs its fonts as plain files, so they load without starting its engine. */
        const val AMIRI = "flutter_assets/assets/fonts/Amiri-Bold.ttf"

        @Volatile
        var loadedAmiri: Typeface? = null

        fun amiri(context: Context): Typeface = loadedAmiri
            ?: Typeface.createFromAsset(context.assets, AMIRI).also { loadedAmiri = it }
    }
}
