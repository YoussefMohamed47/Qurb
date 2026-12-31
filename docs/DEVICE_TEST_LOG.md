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

Seen on another phone, Galaxy A27 (SM-A276B, One UI 9), 2026-12-31: variant B showed a card with the
countdown, "الظُّهْر" and the adhan time, but under the name "Gemini Intelligence". The system reported it as
promoted. Which surface the screenshot shows was not confirmed.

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
