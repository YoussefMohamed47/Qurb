package com.youssef.qurb.widget

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Rect
import android.graphics.Shader
import android.graphics.Typeface
import android.util.SizeF
import android.util.TypedValue
import androidx.annotation.ArrayRes
import androidx.core.graphics.ColorUtils
import androidx.core.graphics.createBitmap
import androidx.core.graphics.withScale
import com.youssef.qurb.R
import com.youssef.qurb.prayer.Prayer
import com.youssef.qurb.quran.linesOf
import java.util.concurrent.ConcurrentHashMap
import kotlin.math.ceil
import kotlin.math.roundToInt

/** The pictures of the widgets. A widget cannot load our fonts, so the lettering is a picture too. */
class PrayerArt(private val context: Context) {
    private val metrics = context.resources.displayMetrics

    /** A solid colour for [prayer], from its sky. White text is readable on it. */
    fun color(prayer: Prayer): Int = context.resources.getIntArray(prayer.sky)[1]

    /** The background of the sky style. [size] and [extraGround], room for the date, are in dp. */
    fun background(
        kind: WidgetKind,
        prayer: Prayer,
        size: SizeF,
        extraGround: Float,
    ): Bitmap = when (kind) {
        WidgetKind.FULL -> skyline(prayer, size, extraGround)
        WidgetKind.RING, WidgetKind.LIST -> risingSky(prayer, size)
        WidgetKind.AYAH, WidgetKind.DHIKR -> shadedSky(prayer, size)
        WidgetKind.PILL -> plain(context.resources.getIntArray(prayer.sky).last())
    }

    /** One pixel is enough: the view stretches it. */
    fun plain(color: Int): Bitmap = createBitmap(1, 1).apply { eraseColor(color) }

    /** A see-through layer with a light edge. */
    fun glass(color: Int, alpha: Int, size: SizeF, radius: Float): Bitmap = draw(size) { paint ->
        drawColor(ColorUtils.setAlphaComponent(color, alpha))
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = 1f
        paint.color = context.getColor(R.color.glass_edge)
        val corner = maxOf(radius - .5f, 0f)
        drawRoundRect(.5f, .5f, size.width - .5f, size.height - .5f, corner, corner, paint)
    }

    /** The sky over a skyline, with dark ground behind the five prayers. */
    private fun skyline(prayer: Prayer, size: SizeF, extraGround: Float): Bitmap = draw(size) { paint ->
        val colors = context.resources.getIntArray(prayer.sky)
        val ground = colors.last()
        val horizon = size.height - GROUND_HEIGHT - extraGround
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

    /** A sky that rises from the bottom edge. */
    private fun risingSky(prayer: Prayer, size: SizeF): Bitmap = draw(size) { paint ->
        drawRisingSky(prayer, size, RISING_RINGS, paint)
    }

    /** The same sky without its lightest ring and darker, because small text covers all of it. */
    private fun shadedSky(prayer: Prayer, size: SizeF): Bitmap = draw(size) { paint ->
        drawRisingSky(prayer, size, RISING_RINGS.dropLast(1), paint)
        drawColor(context.getColor(R.color.widget_shade))
    }

    private fun Canvas.drawRisingSky(prayer: Prayer, size: SizeF, rings: List<Float>, paint: Paint) {
        val colors = context.resources.getIntArray(prayer.sky)
        drawColor(colors.first())
        rings.forEachIndexed { index, radius ->
            paint.color = colors[index + 1]
            drawCircle(size.width / 2, size.height + SUN_BELOW_EDGE, radius, paint)
        }
    }

    /** A ring that fills up to 100 at the adhan. */
    fun ring(progress: Int, size: SizeF): Bitmap = draw(size) { paint ->
        val x = size.width / 2
        val y = size.height / 2
        val radius = minOf(x, y) - RING_MARGIN
        paint.color = context.getColor(R.color.widget_shade)
        drawCircle(x, y, radius, paint)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = RING_WIDTH
        paint.strokeCap = Paint.Cap.ROUND
        paint.color = context.getColor(R.color.widget_track)
        drawCircle(x, y, radius, paint)
        paint.color = context.getColor(R.color.sun)
        // To the left from the top, as Arabic is read. A round cap would show a dot at zero.
        if (progress > 0) {
            drawArc(
                x - radius, y - radius, x + radius, y + radius,
                -90f, -360f * progress / 100, false, paint,
            )
        }
    }

    /** A layer that fills from the right, up to 100 at the adhan. */
    fun fill(color: Int, progress: Int, size: SizeF): Bitmap = draw(size) { paint ->
        paint.color = color
        drawRect(size.width * (100 - progress) / 100, 0f, size.width, size.height, paint)
    }

    /** Like [fill], but it fades out where Samsung cuts the closed Now Bar. See [fillFade]. */
    fun fadingFill(color: Int, progress: Int, size: SizeF): Bitmap = draw(size) { paint ->
        val stops = fillFade(progress)
        val colors = stops.map { ColorUtils.setAlphaComponent(color, (it.alpha * Color.alpha(color)).roundToInt()) }
        paint.shader = LinearGradient(
            0f, 0f, size.width, 0f,
            colors.toIntArray(), stops.map { it.at }.toFloatArray(), Shader.TileMode.CLAMP,
        )
        drawRect(size.width * stops.first().at, 0f, size.width, size.height, paint)
    }

    /** The [name] of a prayer or an extra time. The prayers get the same height, so they share one baseline. */
    fun title(name: String, font: WidgetFont, sp: Float, textColor: Int): Bitmap {
        val paint = textPaint(font, sp, textColor)
        val all = (Prayer.entries.map { it.arabicName } + name).map { boundsOf(it, paint) }
        val top = all.minOf { it.top } - EDGE
        val bottom = all.maxOf { it.bottom } + EDGE
        val own = boundsOf(name, paint)
        val bitmap = newBitmap(own.width() + 2f * EDGE, (bottom - top).toFloat())
        Canvas(bitmap).drawText(name, EDGE - own.left.toFloat(), -top.toFloat(), paint)
        return bitmap
    }

    /** One line of small text in our lettering. */
    fun line(text: String, font: WidgetFont, sp: Float, textColor: Int): Bitmap {
        val paint = textPaint(font, sp, textColor)
        val bounds = Rect().also { paint.getTextBounds(text, 0, text.length, it) }
        val bitmap = newBitmap(bounds.width() + 2f * EDGE, bounds.height() + 2f * EDGE)
        Canvas(bitmap)
            .drawText(text, EDGE - bounds.left.toFloat(), EDGE - bounds.top.toFloat(), paint)
        return bitmap
    }

    /**
     * [text] on as many centred lines as it needs. [sp] is the largest size: it gets smaller until
     * the text fits in [maxWidth] and [maxHeight], in pixels.
     */
    fun paragraph(
        text: String,
        sp: Float,
        textColor: Int,
        maxWidth: Float,
        maxHeight: Float,
        font: WidgetFont = WidgetFont.AMIRI,
    ): Bitmap {
        var size = sp
        while (true) {
            val paint = textPaint(font, size, textColor)
            val bounds = Rect()
            fun widthOf(line: String): Int {
                paint.getTextBounds(line, 0, line.length, bounds)
                return bounds.width() + 2 * EDGE
            }
            val lines = text.split('\n').flatMap { part -> linesOf(part) { widthOf(it) <= maxWidth } }
            val width = lines.maxOf(::widthOf).toFloat()
            // The marks above and below a line can pass the limits the font states, so they are measured.
            val lineBounds = lines.map { line ->
                Rect().also { paint.getTextBounds(line, 0, line.length, it) }
            }
            val top = lineBounds.minOf { it.top }
            val step = maxOf(paint.fontSpacing, (lineBounds.maxOf { it.bottom } - top).toFloat())
            val height = step * lines.size + 2 * EDGE
            // The view shrinks a picture that is still too large, so no part of the text is lost.
            if ((width <= maxWidth && height <= maxHeight) || size <= MIN_PARAGRAPH_SP) {
                val bitmap = newBitmap(width, height)
                val canvas = Canvas(bitmap)
                lines.forEachIndexed { index, line ->
                    val x = (width - lineBounds[index].width()) / 2 - lineBounds[index].left
                    canvas.drawText(line, x, EDGE - top + step * index, paint)
                }
                return bitmap
            }
            size -= 1
        }
    }

    private fun textPaint(font: WidgetFont, sp: Float, textColor: Int) =
        Paint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = typefaceOf(context, font)
            textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, metrics)
            color = textColor
        }

    private fun boundsOf(name: String, paint: Paint) = Rect().also {
        paint.getTextBounds(name, 0, name.length, it)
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

    /** Draws in dp. */
    private fun draw(size: SizeF, block: Canvas.(Paint) -> Unit): Bitmap {
        val bitmap = newBitmap(size.width * metrics.density, size.height * metrics.density)
        Canvas(bitmap).withScale(metrics.density, metrics.density) {
            block(Paint(Paint.ANTI_ALIAS_FLAG))
        }
        return bitmap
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
        val RISING_RINGS = listOf(185f, 144f, 103f, 62f)
        const val SUN_BELOW_EDGE = 24f
        const val RING_MARGIN = 13f
        const val RING_WIDTH = 6f

        const val MIN_PARAGRAPH_SP = 9f

        /** Pixels around the lettering, for its smooth edges. */
        const val EDGE = 2

        /** Flutter packs its fonts as plain files, so they load without starting its engine. */
        const val FONTS = "flutter_assets/assets/fonts/"

        val typefaces = ConcurrentHashMap<WidgetFont, Typeface>()

        fun typefaceOf(context: Context, font: WidgetFont): Typeface = typefaces.getOrPut(font) {
            val file = when (font) {
                WidgetFont.AMIRI -> "Amiri-Bold.ttf"
                WidgetFont.PLEX -> "IBMPlexSansArabic-SemiBold.ttf"
            }
            Typeface.createFromAsset(context.assets, FONTS + file)
        }
    }
}
