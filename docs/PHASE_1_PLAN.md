# Phase 1 plan: Now Bar proof of concept

**Status: approved 2026-12-31. Steps 1-6 are written; step 7 (the phone test) is next.** Requirements: [PRD.md](PRD.md), Phase 1.

## What we learned before starting (read 2026-12-31)

| Finding | Source | Effect |
|---|---|---|
| On One UI 9.0 (Galaxy A07 and A26), the plain notification got **no** Now Bar entry. Adding `automation` + `automationPackage` did | [Unofficial test repo](https://github.com/tigerduck-app/android-dynamic-island-test) | Variant B is the likely winner. The PRD said no One UI 9 results were found; these are newer. Not tested on an S25 FE |
| The same source says an entry stays pending while its own app is open | Same | Test from the lock screen |
| `POST_PROMOTED_NOTIFICATIONS` is a manifest permission with no prompt | [Android docs](https://developer.android.com/develop/ui/views/notifications/live-update) | Only the normal notification permission is requested |
| Google lists upcoming events as an unsuitable use of Live Updates, and asks apps not to repost dismissed ones | Same | Acceptable for a personal app. A dismissed entry returns only at the next prayer, as the PRD says |
| `USE_EXACT_ALARM` is granted automatically and cannot be revoked. `SCHEDULE_EXACT_ALARM` can be, which cancels the alarms | [Android docs](https://developer.android.com/develop/background-work/services/alarms) | Use `USE_EXACT_ALARM`. Its Google Play limits do not matter here |
| Alarms are cleared on shutdown and can be restored only if the app was opened once | Same | Boot receiver |
| `adhan2` 0.0.7 (MIT) has the Egyptian method, 19.5 / 17.5, and per-prayer minute adjustments | [adhan-kotlin](https://github.com/batoulapps/adhan-kotlin) | Use it from Kotlin. Confirm the latest version when adding it |

## Proposed technical choices

- **minSdk 36** (now 24). There is one phone, on Android 17, so old-version branches are dead code.
- **`setExactAndAllowWhileIdle`**, not `setAlarmClock`, which is more exact but shows an alarm icon all
  day. Switch only if the phone log shows late alarms.
- **One alarm at a time,** always for the next change: the adhan, or 10 minutes after it. Each alarm
  sets the following one, and the 30-minute location check repairs the chain if one is lost.
- **Location:** the platform `LocationManager`, coarse, from a 30-minute `WorkManager` job.
- **Last known place first.** With approximate location, Android gives an app a new reading only once
  every 10 minutes. On the Galaxy A27 (2026-12-31) a second request ended after 30 seconds with nothing,
  while the phone knew its place from 2 minutes before. A new reading is requested only if the last known
  place is older than 30 minutes.
- **Meaningful move: 5 km.** East-west, that shifts prayer times by roughly 10-15 seconds in Egypt.
- **Storage:** `SharedPreferences` on the Kotlin side: last location, area name, method, offsets, variant.

## Steps

1. **Setup.** minSdk, dependencies, permissions, app name قُرب in `strings.xml`.
2. **Prayer logic, pure Kotlin.** `Prayer`, day calculation, and `stateAt(now)` returning `Countdown`
   or `AdhanNow`. Tests are written here.
3. **Notification.** One builder with variants A and B. Samsung extras in their own file.
4. **Staying alive.** One `reschedule()` function, called by the alarms and by the boot,
   package-replaced, time and time zone receivers.
5. **Location.** Permission flow (approximate, then "Allow all the time" from settings), the periodic
   check, and the area name with an offline fallback.
6. **Test screen in Flutter.** A button per variant, the two promotion checks, the promotion settings
   shortcut, battery exemption, the sleeping apps explanation, method and offsets.
7. **Stop.** Youssef tries A and B on the phone and fills in [DEVICE_TEST_LOG.md](DEVICE_TEST_LOG.md).
8. **Variant C**, at most 5 attempts. The expanded five-prayer view, the filling background and the
   calligraphy belong here, because A and B cannot use a custom layout. Youssef asked for the five
   prayers on 2026-12-31, after B appeared on the phone.

## The five-prayer strip

- **A and B:** one bar in five parts (`ProgressStyle`). Android allows no text under the parts.
- **C, attempt 1:** five columns with the name, a bar and the time. They are sent only as Samsung extras,
  so the notification underneath stays an official Live Update.
- The bar of the next prayer fills between the adhan before it and its own. It is redrawn about every 5 to
  15 minutes with an alarm that never wakes the phone.
- Read in SystemUI of the Galaxy A27 (SM-A276B, Android SDK 37) on 2026-12-31: it takes
  `expandedRemoteView`, `nowbarExpandRemoteView` and `chronometerRemoteView` from the notification. It
  draws the last two for this app on the A27 (seen 2026-12-31). The first was not seen.
- **C, attempt 2:** the painted sky behind the open Now Bar, a filling colour behind the closed one
  (`nowbarRemoteView`) and a coloured status bar chip (`chipBgColor`). All three were seen on the A27.
  Samsung drew its own two lines and its `chronometerRemoteView` on top of our view. Read in its lock screen
  app (`com.samsung.android.app.clockpack`): it always shows those lines. So `nowbarPrimaryInfo` and
  `nowbarSecondaryInfo` are sent with an invisible character, and the countdown view is not sent. That fix
  was seen on the A27. The open view needs a corner radius of 36dp, the same as Samsung's card. Samsung also leaves a light edge at both sides of the closed view. A and B cannot have a background.
- **The card in the shade cannot have a background on the A27.** Its notification service removes
  `expandedRemoteView` from every app that is not on Samsung's own list (read in `services.jar`, and the key was
  missing from the posted notification). Not checked on the S25 FE.
- **"Gemini Intelligence" as the app name:** Samsung's framework writes this fixed text on any standard
  notification that has the `automation` extra. The app cannot change it in variant B.

## Tests

- Next prayer: before Fajr, between prayers, exactly at the adhan
- Rollover after Isha, including the end of a month and of a year
- Adhan state: first moment, 9:59 and 10:00
- Time zone change, and both Egyptian daylight saving changes
- Offsets are applied once and to the right prayer
- A late alarm still gives the correct state for "now"

## Assumed unless Youssef says otherwise

- A dismissed notification stays hidden until the next adhan, unless a variant is chosen in the app.
- No adhan sound: the notification is silent. The PRD does not mention sound.
- Friday shows "الظهر", not "الجمعة".
- Before the first location is known, the app asks for it and posts nothing. It does not guess a city.
- If location is refused later, the last known place is kept.

## Risks

- Samsung can remove the undocumented extra in any update.
- Samsung may put the app to sleep despite the battery exemption. The full-day test shows this.
- An official Egyptian timetable may differ by a minute or so from the calculation. Offsets fix that.

## Not needed for Phase 1

The PRD's three open decisions (extra tafsir books, group wird times, unconfirmed ideas) affect later
phases only.
