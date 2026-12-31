# Device Test Log

What was actually seen on the Galaxy S25 FE. A phase is done only when its results are here.
Do not write a result that was not seen on the phone.

One UI / Android / build number: _not recorded yet_

## Phase 1: Now Bar variants

Leave the app before looking. Test with no other Live Update (music, timer, call) running.

| Variant | `canPostPromoted` | `hasPromotable` | Now Bar | Lock screen | Shade | Date and notes |
|---|---|---|---|---|---|---|
| A. Official | | | | | | |
| B. Automation extra | | | | | | |
| C. Samsung custom, attempt 1 | | | | | | |
| C. Samsung custom, attempt 2 (sky background) | | | | | | |

Seen on another phone, Galaxy A27 (SM-A276B, One UI 9), 2026-12-31: variant B showed a card with the
countdown, "الظُّهْر" and the adhan time, but under the name "Gemini Intelligence". The system reported it as
promoted. Which surface the screenshot shows was not confirmed.

Same phone, same day, variant C attempt 1: the system reported it as promoted. The countdown view was drawn in
the shade and in the Now Bar on the lock screen, under the Gemini icon. A tap on the Now Bar opened the five
prayers with their bars and times. The status bar chip lost its coloured background. The expanded card in the
shade was not seen.

Same phone, same day, variant C attempt 2: the closed Now Bar showed our view with its background, and only ours
after Samsung's own lines were made invisible. At the adhan it changed to "حان الآن" by itself. The open Now Bar
showed the painted sky and the five prayers; its corners were square, and the fix for that was not seen yet. The
status bar chip took the colour of the prayer. The card in the shade had no background: the system removed it.
Not seen: the change to the next prayer after 10 minutes.

## Phase 1: done checklist

| Check | Result | Date and notes |
|---|---|---|
| Next prayer shows in Now Bar, lock screen and shade | | |
| Full day, switched through all five prayers | | |
| Came back after a reboot | | |
| Came back after an app update | | |
| Correct after a time or time zone change | | |
| Times match a trusted Egyptian timetable | | |
| Battery after one day (target 1-2% or less) | | |

## Phase 2, step 1: the 4x2 prayer widget

| Check | Result | Date and notes |
|---|---|---|
| Looks right on the home screen, also after a resize | | |
| Looks right on the lock screen through LockStar | | |
| The countdown runs on the lock screen | | |
| "حان الآن" at the adhan, then the next prayer after 10 minutes | | |
| Came back after a reboot | | |

Seen on the Galaxy A27 (SM-A276B, One UI 9), 2026-12-31: the widget looked like the design on the home screen,
the countdown ran and matched the one in the status bar, and the bar of Dhuhr was partly filled. Not tested
there: resize, lock screen, the adhan state, reboot.
Later the same day it also looked right after it was made taller, and showed the area with its city.

## Phase 2, step 2: ring, pill and list widgets

| Check | Result | Date and notes |
|---|---|---|
| Ring (2x2) looks right, also after a resize | | |
| Pill (4x1) looks right, also after a resize | | |
| List (2x3) looks right, also after a resize | | |
| All three on the lock screen through LockStar | | |

Seen on the Galaxy A27 (SM-A276B, One UI 9), 2026-12-31, before the widget settings were added: the ring and
the list looked right on the home screen at their default sizes. The pill was not placed. Not tested there:
resize, lock screen, the adhan state.

## Phase 2, step 3: widget settings

| Check | Result | Date and notes |
|---|---|---|
| The preview matches the widget on the home screen | | |
| Each of the four styles saves and shows | | |
| Two widgets keep different settings | | |
| Settings are kept after a reboot | | |
| The phone's widget list shows a preview, not the app icon | | |

Seen on the Galaxy A27 (SM-A276B, One UI 9), 2026-12-31: the preview matched the widget, all four styles showed in
the preview of the ring, and one colour was saved and showed on the home screen while the other widgets kept their
look. Not tested there: a reboot, the phone's widget list.
