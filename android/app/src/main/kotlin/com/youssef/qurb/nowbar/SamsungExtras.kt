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
    private const val EXPANDED_VIEW = "android.ongoingActivityNoti.expandedRemoteView"
    private const val NOW_BAR_EXPANDED_VIEW = "android.ongoingActivityNoti.nowbarExpandRemoteView"
    private const val COUNTDOWN_VIEW = "android.ongoingActivityNoti.chronometerRemoteView"
    private const val COUNTDOWN_POSITION = "android.ongoingActivityNoti.chronometerRemoteViewPosition"
    private const val COUNTDOWN_TAG = "android.ongoingActivityNoti.chronometerRemoteViewTag"
    private const val NOW_BAR_COUNTDOWN_POSITION =
        "android.ongoingActivityNoti.nowbarChronometerPosition"

    /** The only style value known to be accepted. */
    private const val CARD_STYLE = 1

    /** The countdown takes the place of the main text. */
    private const val MAIN_TEXT = 1

    val isSamsung: Boolean get() = Build.MANUFACTURER.equals("samsung", ignoreCase = true)

    fun automation(packageName: String): Bundle = Bundle().apply {
        putBoolean(AUTOMATION, true)
        putString(AUTOMATION_PACKAGE, packageName)
    }

    /** [countdown] is null while there is nothing to count down to. */
    fun customViews(strip: RemoteViews, countdown: RemoteViews?): Bundle = Bundle().apply {
        putInt(STYLE, CARD_STYLE)
        putParcelable(EXPANDED_VIEW, strip)
        putParcelable(NOW_BAR_EXPANDED_VIEW, strip)
        if (countdown != null) {
            putParcelable(COUNTDOWN_VIEW, countdown)
            putInt(COUNTDOWN_POSITION, MAIN_TEXT)
            putInt(NOW_BAR_COUNTDOWN_POSITION, MAIN_TEXT)
            putString(COUNTDOWN_TAG, "countdown")
        }
    }
}
