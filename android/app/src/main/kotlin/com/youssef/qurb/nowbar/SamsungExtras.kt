package com.youssef.qurb.nowbar

import android.content.Context
import android.graphics.Color
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.RemoteViews
import androidx.core.graphics.createBitmap

/**
 * Undocumented Samsung keys. Samsung can remove them in any update, so the notification must stay
 * correct without them.
 */
object SamsungExtras {
    private const val AUTOMATION = "android.ongoingActivityNoti.automation"
    private const val AUTOMATION_PACKAGE = "android.ongoingActivityNoti.automationPackage"

    private const val STYLE = "android.ongoingActivityNoti.style"

    /** The card in the shade. One UI 9 removes it unless the app is on Samsung's own list. */
    private const val EXPANDED_VIEW = "android.ongoingActivityNoti.expandedRemoteView"
    private const val NOW_BAR_EXPANDED_VIEW = "android.ongoingActivityNoti.nowbarExpandRemoteView"
    private const val CHIP_VIEW = "android.ongoingActivityNoti.chipExpandedView"
    private const val CHIP_COLOR = "android.ongoingActivityNoti.chipBgColor"

    /** Without it, Samsung draws the app icon instead of the small icon. */
    private const val SMALL_ICON_ONLY = "android.showSmallIcon"

    /** "Live notifications for all apps" in the developer options. Read in One UI 9's SystemUI. */
    private const val ALL_APPS_SETTING = "enable_notification_nowbar_test"

    /** A view inside the closed card, beside the icon. Samsung's name for it is a countdown. */
    private const val CLOSED_CONTENT = "android.ongoingActivityNoti.chronometerRemoteView"
    private const val CLOSED_CONTENT_POSITION = "android.ongoingActivityNoti.nowbarChronometerPosition"

    /** The same for the card in the shade: [CLOSED_CONTENT] takes the place of the title there. */
    private const val SHADE_CONTENT_POSITION = "android.ongoingActivityNoti.chronometerRemoteViewPosition"

    /** The second line in the shade. A blank one hides it: without it, Samsung takes our text. */
    private const val SECOND_LINE = "android.ongoingActivityNoti.secondaryInfo"

    /** [CLOSED_CONTENT] takes the whole space beside the icon, without Samsung's two lines. */
    private const val CONTENT_ONLY = 1

    /** Samsung's two lines without [CLOSED_CONTENT]. The shade still shows it. */
    private const val TEXT_ONLY = 2

    /** A view over the whole closed card. */
    private const val FULL_VIEW = "android.ongoingActivityNoti.nowbarRemoteView"
    private const val ICON = "android.ongoingActivityNoti.nowbarIcon"
    private const val CLOSED_FIRST_LINE = "android.ongoingActivityNoti.nowbarPrimaryInfo"
    private const val CLOSED_SECOND_LINE = "android.ongoingActivityNoti.nowbarSecondaryInfo"

    /** A character with no width. For an empty line, Samsung takes the title instead. */
    private const val INVISIBLE = "\u200B"

    /** Not 0: SystemUI has a check that can hide the chip at 0. */
    private const val ALMOST_CLEAR = 0x01000000

    private const val COVER_SIZE = 96
    private const val COVER_MARK = 6

    /** Samsung draws the icon at 70% over the circle. Together they have the grey of the card, on the S25 FE. */
    private const val COVER_COLOR = 0xFF111111.toInt()

    /** The only style value known to be accepted. */
    private const val CARD_STYLE = 1

    val isSamsung: Boolean get() = Build.MANUFACTURER.equals("samsung", ignoreCase = true)

    /** False when the phone does not say, so the notification keeps the extra that it may need. */
    fun allAppsAllowed(context: Context): Boolean = try {
        Settings.Secure.getInt(context.contentResolver, ALL_APPS_SETTING, 0) == 1
    } catch (_: SecurityException) {
        false
    }

    fun automation(packageName: String): Bundle = Bundle().apply {
        putBoolean(AUTOMATION, true)
        putString(AUTOMATION_PACKAGE, packageName)
    }

    /**
     * Samsung's own closed card with [plain] on it and no icon. The card in the shade shows [plain] too.
     * [open] is the whole card after a tap, and [chip] is in the status bar.
     */
    fun plainCard(chip: RemoteViews, plain: RemoteViews, open: RemoteViews): Bundle = Bundle().apply {
        putInt(STYLE, CARD_STYLE)
        putInt(CHIP_COLOR, ALMOST_CLEAR)
        putParcelable(ICON, clearIcon())
        putParcelable(CHIP_VIEW, chip)
        putParcelable(EXPANDED_VIEW, open)
        putParcelable(NOW_BAR_EXPANDED_VIEW, open)
        putBoolean(SMALL_ICON_ONLY, true)
        putParcelable(CLOSED_CONTENT, plain)
        putInt(CLOSED_CONTENT_POSITION, CONTENT_ONLY)
        putInt(SHADE_CONTENT_POSITION, CONTENT_ONLY)
        putString(SECOND_LINE, " ")
    }

    /**
     * Goes over [plainCard] for the Always On Display. Samsung draws the place of the icon there as a light grey
     * circle, whatever its colour is, so an icon in the colour of the card covers it.
     */
    fun dimCard(): Bundle = Bundle().apply {
        val cover = createBitmap(COVER_SIZE, COVER_SIZE)
        cover.eraseColor(COVER_COLOR)
        // Samsung turns a grey icon white and makes it smaller. This corner is cut off, and it is not grey.
        for (x in 0 until COVER_MARK) for (y in 0 until COVER_MARK) cover.setPixel(x, y, Color.BLUE)
        putParcelable(ICON, Icon.createWithBitmap(cover))
    }

    /**
     * Goes over [plainCard] or [dimCard], and puts [full] over the whole closed card, tinted with [color]. Samsung
     * draws a dark circle over it unless the same card showed [plainCard] first.
     */
    fun fullCard(color: Int, full: RemoteViews): Bundle = Bundle().apply {
        putInt(CHIP_COLOR, color)
        putParcelable(ICON, clearIcon())
        putParcelable(FULL_VIEW, full)
        putInt(CLOSED_CONTENT_POSITION, TEXT_ONLY)
        putString(CLOSED_FIRST_LINE, INVISIBLE)
        putString(CLOSED_SECOND_LINE, INVISIBLE)
    }

    private fun clearIcon(): Icon = Icon.createWithBitmap(createBitmap(1, 1))
}
