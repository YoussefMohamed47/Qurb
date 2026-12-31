package com.youssef.qurb.nowbar

import android.os.Build
import android.os.Bundle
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
    private const val NOW_BAR_VIEW = "android.ongoingActivityNoti.nowbarRemoteView"
    private const val NOW_BAR_MAIN_TEXT = "android.ongoingActivityNoti.nowbarPrimaryInfo"
    private const val NOW_BAR_SUB_TEXT = "android.ongoingActivityNoti.nowbarSecondaryInfo"
    private const val CHIP_COLOR = "android.ongoingActivityNoti.chipBgColor"

    /** A zero-width space. An empty text makes Samsung use the title of the notification instead. */
    private const val INVISIBLE = "\u200B"

    /** The only style value known to be accepted. */
    private const val CARD_STYLE = 1

    val isSamsung: Boolean get() = Build.MANUFACTURER.equals("samsung", ignoreCase = true)

    fun automation(packageName: String): Bundle = Bundle().apply {
        putBoolean(AUTOMATION, true)
        putString(AUTOMATION_PACKAGE, packageName)
    }

    /**
     * [closed] has its own text and countdown, but the Now Bar also draws Samsung's two lines on top
     * of it. So those lines are sent as invisible, and Samsung's `chronometerRemoteView` is not sent.
     */
    fun customViews(color: Int, closed: RemoteViews, open: RemoteViews): Bundle = Bundle().apply {
        putInt(STYLE, CARD_STYLE)
        putInt(CHIP_COLOR, color)
        putParcelable(NOW_BAR_VIEW, closed)
        putString(NOW_BAR_MAIN_TEXT, INVISIBLE)
        putString(NOW_BAR_SUB_TEXT, INVISIBLE)
        putParcelable(EXPANDED_VIEW, open)
        putParcelable(NOW_BAR_EXPANDED_VIEW, open)
    }
}
