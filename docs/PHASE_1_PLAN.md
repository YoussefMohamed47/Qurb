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
- **Location:** the platform `LocationManager`, from a 30-minute `WorkManager` job. Precise since 2026-12-31, low power
  (no GPS). See [PRD.md](PRD.md).
- **Last known place first.** With approximate location, Android gives an app a new reading only once
  every 10 minutes. On the Galaxy A27 (2026-12-31) a second request ended after 30 seconds with nothing,
  while the phone knew its place from 2 minutes before. A new reading is requested only if the last known
  place is older than 30 minutes.
- **Meaningful move: 1 km,** for the area name. It was 5 km until 2026-12-31. East-west, 5 km shifts prayer times by
  only 10-15 seconds in Egypt, but it kept a wrong name on the screen.
- **Storage:** `SharedPreferences` on the Kotlin side: last location, area name, method, offsets, variant.

## Steps

1. **Setup.** minSdk, dependencies, permissions, app name قُرب in `strings.xml`.
2. **Prayer logic, pure Kotlin.** `Prayer`, day calculation, and `stateAt(now)` returning `Countdown`
   or `AdhanNow`. Tests are written here.
3. **Notification.** One builder with variants A and B. Samsung extras in their own file.
4. **Staying alive.** One `reschedule()` function, called by the alarms and by the boot,
   package-replaced, time and time zone receivers.
5. **Location.** Permission flow (precise, then "Allow all the time" from settings), the periodic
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
- **The icon circle on the closed Now Bar** (S25 FE, 2026-12-31): without the `automation` extra, Samsung draws a 32dp
  circle on top of our view, at the start of the phone's language. Its code sets no colour or icon in it when there is a
  custom view, and no extra hides it. So the closed view has the colour of the circle at that end, and keeps its text away
  from it. Dark mode was measured; the white of light mode is a guess.
- **D, the whole card** (2026-12-31): Youssef asked for the closed Now Bar to use all of its space. Samsung's layout cuts our
  view to 88% of the card, so C cannot. In D, the card is Samsung's own with our app icon. It is tinted with `chipBgColor`: a gradient
  that fades to transparent, at 30% to 40% strength, so not a solid colour. Our name and
  countdown go beside it as `chronometerRemoteView` with `nowbarChronometerPosition` 1. Lost against C: the filling
  background. The opened card is the same. Youssef saw this on the S25 FE and prefers it to C.
- **D, attempt 2** (2026-12-31): he asked for a card with no icon and no tint, like a photo of another phone. The icon is sent as
  one clear pixel (`nowbarIcon`, with `android.showSmallIcon` so the app icon does not replace it). `chipBgColor` is an almost clear
  colour, not 0, because SystemUI has a check that can hide the chip at 0. Samsung always keeps the space of the icon, so the left side
  stays empty. The status bar chip loses its background too. Seen on the S25 FE's lock screen; the chip was not checked.
- **D, attempt 3** (2026-12-31): Youssef asked for the fill of C in D, without the black end. The pill of C, in a lighter unfilled
  colour, is inside Samsung's card, beside our small icon in a circle of the prayer's colour. The pill cannot reach the edges of the card:
  Samsung cuts our view to about 154dp of its 226dp. A thin bar was written first and never seen. Seen on the S25 FE at 13:19. Youssef
  adopted it, and A, B and C were removed ([ADR-0003](adr/0003-now-bar-uses-samsungs-card.md)).
- **The place of the Now Bar** is Samsung's: no extra moves it. On the S25 FE it is at y 1677 to 1845 of 2340, above the row
  of the flashlight and camera buttons. Read in `com.samsung.android.app.aodservice`: when the fingerprint sensor is under the
  screen and within its lowest 22%, the Now Bar goes above the sensor (its height plus 7.8% of the screen). The S25 FE's
  sensor is at y 2004 to 2229. Ultra phones have it higher, so their Now Bar fits between the buttons. The rule reads the
  hardware and not whether a fingerprint is registered. A pill widget placed there with LockStar is the only idea left, not tried.
- **The card in the shade cannot have a background on the A27.** Its notification service removes
  `expandedRemoteView` from every app that is not on Samsung's own list (read in `services.jar`, and the key was
  missing from the posted notification). Not checked on the S25 FE.
  Seen on the S25 FE too, 2026-12-31: `expandedRemoteView` was missing from the posted notification.
- **The card in the shade draws our closed view** (read in the S25 FE's SystemUI, 2026-12-31): with
  `chronometerRemoteViewPosition` 1, `chronometerRemoteView` takes the place of the title. The same view goes to the
  closed Now Bar, which cuts it at 60dp. So `now_bar_content.xml` has the pill in the first 60dp and the five prayers
  under it, and only the shade shows them. Youssef asked for the name, the time left and the bars there.
- **The status bar chip** (read in the S25 FE's SystemUI, 2026-12-31): Samsung looks for a countdown inside
  `chronometerRemoteView`, finds none it can use in our pill, and shows only the icon. So `chipExpandedView` is sent with the
  name and the countdown. It takes the place of the icon. It can be 120dp wide at most, and the icon comes back when there is no room.
- **The space at the end of the closed Now Bar** (S25 FE, 2026-12-31) is 21dp, and 12dp before the icon. Samsung's layout
  leaves 6.6% of the card and a 6dp margin there, and cuts what goes over it. `nowbarRemoteView` reaches further, but with it
  Samsung draws a dark circle with no icon on top, as in C. So the pill stays as it is.
  Read again the same day: the dark circle is Samsung's own icon holder. With `nowbarRemoteView` its code hides only the text, and
  returns before it colours that holder. It is made clear only with the `automation` extra, on the path without a custom view and
  with the Gemini icon. `nowbarRemoteView` would not fill the card either: its area ends 6.6% before the edge. Only Samsung's own
  tint (`chipBgColor`) covers the whole card. No public project that was found and could be opened uses `nowbarRemoteView`.
- **The whole card without the circle** (S25 FE, 2026-12-31): Samsung clears the icon holder while it draws a card with a clear
  `chipBgColor` and icon. If `nowbarRemoteView` comes after that, on the same card, the holder stays clear. Samsung builds the card
  again at every waking, so this must be repeated each time. In the full card, `chipBgColor` can be dark without a circle, and
  `nowbarChronometerPosition` 2 keeps `chronometerRemoteView` out of the closed card while the shade still shows it. Negative margins
  do not help: Samsung cuts them. Adopted in [ADR-0005](adr/0005-now-bar-fills-the-whole-card.md).
- **The Gemini colours around the closed Now Bar** are a layer that Samsung draws for any notification with the
  `automation` extra (read in the S25 FE's SystemUI and `com.samsung.android.app.aodservice`, 2026-12-31). SystemUI
  needs that extra only for apps outside Samsung's list, and not at all when "Live notifications for all apps" is on
  in the developer options. So variant C leaves the extra out while that option is on, and puts it back at the next
  refresh, within about 5 minutes of use, if it is turned off. Not tested on the phone yet.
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

- A dismissed notification stays hidden until the next adhan, unless it is brought back from the Now Bar status screen.
- No adhan sound: the Now Bar notification is silent. On 2026-12-31 Youssef asked for the adhan as a separate notification: "Adhan
  notification" in [PRD.md](PRD.md).
- Friday shows "الظهر", not "الجمعة". Youssef changed this on 2026-12-31: it now shows "الجمعة" ([PRD.md](PRD.md)).
- Before the first location is known, the app asks for it and posts nothing. It does not guess a city.
- If location is refused later, the last known place is kept.

## Risks

- Samsung can remove the undocumented extra in any update.
- Samsung may put the app to sleep despite the battery exemption. The full-day test shows this.
- An official Egyptian timetable may differ by a minute or so from the calculation. Offsets fix that.

## Not needed for Phase 1

The PRD's three open decisions (extra tafsir books, group wird times, unconfirmed ideas) affect later
phases only.
