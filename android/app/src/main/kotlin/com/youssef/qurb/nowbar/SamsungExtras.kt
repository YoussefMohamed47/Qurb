package com.youssef.qurb.nowbar

import android.content.Context
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.RemoteViews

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
    private const val CHIP_COLOR = "android.ongoingActivityNoti.chipBgColor"

    /** Without it, Samsung draws the app icon instead of the small icon. */
    private const val SMALL_ICON_ONLY = "android.showSmallIcon"

    /** "Live notifications for all apps" in the developer options. Read in One UI 9's SystemUI. */
    private const val ALL_APPS_SETTING = "enable_notification_nowbar_test"

    /** A view inside the closed card, beside the icon. Samsung's name for it is a countdown. */
    private const val CLOSED_CONTENT = "android.ongoingActivityNoti.chronometerRemoteView"
    private const val CLOSED_CONTENT_POSITION = "android.ongoingActivityNoti.nowbarChronometerPosition"

    /** [CLOSED_CONTENT] takes the whole space beside the icon, without Samsung's two lines. */
    private const val CONTENT_ONLY = 1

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
     * Samsung's own closed card, with our small icon in a circle of [color] and [closed] beside it.
     * [open] is the whole card after a tap.
     */
    fun customViews(color: Int, closed: RemoteViews, open: RemoteViews): Bundle = Bundle().apply {
        putInt(STYLE, CARD_STYLE)
        putInt(CHIP_COLOR, color)
        putParcelable(EXPANDED_VIEW, open)
        putParcelable(NOW_BAR_EXPANDED_VIEW, open)
        putBoolean(SMALL_ICON_ONLY, true)
        putParcelable(CLOSED_CONTENT, closed)
        putInt(CLOSED_CONTENT_POSITION, CONTENT_ONLY)
    }
}
