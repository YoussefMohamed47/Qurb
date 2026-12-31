# PRD: Qurb (قُرب), a personal Islamic app with an always-on Now Bar

Owner: Youssef. Personal use only, not going to Google Play.
Target device: Samsung Galaxy S25 FE, One UI 9.0 (Android 17).
App name: **Qurb**, shown as **قُرب** (working name, may change later).
Flutter project name: `qurb`. Android package: `com.youssef.qurb`.

Create the project with:

```
flutter create --org com.youssef --platforms android qurb
```

Keep the display name in one place so it is easy to rename.

## How to work on this

1. Read this whole file.
2. Ask the questions in "Open decisions", plus anything unclear.
3. Propose a plan for **Phase 1 only** and wait for approval.
4. Write the code and tests, then stop. Youssef tries it on his phone.
5. Do not start a later phase until the previous one is confirmed on the device.

Get confirmation before running anything that changes the project or git.

## Goal

The next prayer stays visible **all the time** in the Samsung Now Bar, on the lock screen and in the notification shade. The app should then replace Glassify (many themes locked, Now Bar not always showing), Ayah, Golden Quran and a separate adhkar app.

**Top priority: the Now Bar stays visible.** When a trade-off comes up, this wins.

## Tech direction

- Now Bar, alarms, boot handling and widgets: native **Kotlin**.
- Quran, adhkar, hadith and settings screens: **Flutter**, with a platform channel to the Kotlin side.
- Flutter side: Clean Architecture, Cubit/BLoC, Freezed, build_runner.
- The Now Bar and the widgets must keep working when the Flutter engine is not running. Kotlin must read what it needs from native storage.
- Offline first. No backend.

---

## Phase 1: Now Bar proof of concept

Purpose: find out what One UI 9 accepts from a self-built app. Keep it small.

### What it does

1. The user opens the app and grants notifications and location.
2. The app calculates today's prayer times on the device.
3. It posts one ongoing notification: next prayer name, adhan time, live countdown.
4. At adhan time it shows "حان الآن وقت العصر" for about 10 minutes, then switches to the next prayer.
5. After Isha it counts down to tomorrow's Fajr.
6. It survives a reboot, an app update, and a change of time or time zone.

### Test screen: one button per variant

Done on 2026-12-31: a fourth variant, D, was adopted, and A, B and C were removed
([ADR-0003](adr/0003-now-bar-uses-samsungs-card.md)). The screen now shows only the status checks. The table stays as a record.

| Variant | What to post |
|---|---|
| A. Official | Standard Android Live Update, no Samsung extras |
| B. Official + one extra | Variant A plus only `android.ongoingActivityNoti.automation = true` and `android.ongoingActivityNoti.automationPackage = <package>` |
| C. Samsung custom | Samsung `android.ongoingActivityNoti.*` extras with custom RemoteViews, to get close to the target design |

Also show on this screen:
- `NotificationManager.canPostPromotedNotifications()`
- `Notification.hasPromotableCharacteristics()`
- a shortcut to `Settings.ACTION_APP_NOTIFICATION_PROMOTION_SETTINGS` (handle `ActivityNotFoundException`)

Limit variant C to about 5 attempts. If it still fails, continue with A or B.

### Official Live Update rules

- Manifest: `android.permission.POST_PROMOTED_NOTIFICATIONS`, and the normal runtime `POST_NOTIFICATIONS`
- `setOngoing(true)` and `setRequestPromotedOngoing(true)` (AndroidX core 1.17.0+)
- `contentTitle` must be set
- Style: standard, BigText, Call, Progress or Metric
- No `customContentView`, no `setColorized(true)`, not a group summary
- Channel importance above `IMPORTANCE_MIN`
- Countdown: `setWhen(nextPrayerMillis)`, `setUsesChronometer(true)`, `setChronometerCountDown(true)`

The system runs the countdown. Do not update the notification every second.

### Known and unknown

Reported by others, **not verified on this phone**:
- The published guide to the Samsung extras was written for One UI 7, when Samsung had to approve each app.
- One developer found that on One UI 8.5 the decorative extras broke promotion, and that the single `automation` extra was what worked. The same source says the entry stays pending while its own app is in the foreground, so test from the lock screen.
- No documented results for One UI 9 were found.
- One UI 8 beta had a developer option called "Live notifications for all apps". Look for it if nothing shows.

Good sign: Youssef used an app called Prayer Times that kept its Now Bar entry visible.

### Target design (collapsed)

- Large Arabic calligraphy prayer name on one side
- Countdown on the other side, with the adhan time under it
- Background that fills up as the adhan gets closer, updated in steps of a few minutes
- One color per prayer; stronger color in the last 10 minutes
- Expanded: the five prayers with their times and progress

Inspired by a video of Glassify. Create our own artwork with a freely licensed Arabic font. Do not copy Glassify's assets.

### Staying alive

- `AlarmManager` exact alarm at each prayer time. No permanently running service unless testing shows it is needed.
- Boot, package-replaced, time and time zone receivers.
- Ask to exempt the app from battery optimization, and explain Samsung's sleeping apps list.
- If the notification is dismissed, bring it back at the next prayer.
- Music, calls and timers share the Now Bar and may cover it for a while. This is expected.

### Prayer times and location

- Calculate offline with the `adhan` library. Default method: Egyptian. Make the method and per-prayer minute offsets adjustable.
- Location is automatic, checked about every 30 minutes.
- Use approximate location, no GPS. Needs `ACCESS_COARSE_LOCATION` and `ACCESS_BACKGROUND_LOCATION`.
- Recalculate and update the area name only after a meaningful move.
- With no internet, keep the last area name and still calculate the times.
- Android computes background location only a few times per hour, so 30 minutes is a target and not a guarantee.

### Phase 1 is done when

- [ ] It is known which of A, B and C appears in the Now Bar on the S25 FE
- [ ] The next prayer shows in the Now Bar, lock screen and notification shade
- [ ] It ran a full day and switched correctly through all five prayers
- [ ] It came back after a reboot
- [ ] Times were compared with a trusted Egyptian timetable
- [ ] Battery use after one day was checked (rough target: 1-2% or less)

Tests: next-prayer selection, rollover after Isha, the 10-minute adhan state, time zone change.

---

## Phase 2: Widgets (replaces Glassify)

- Home screen widgets: prayer times, and a random ayah.
- Youssef uses **Good Lock** to place widgets on the lock screen, so the same widgets must look right there.
- The prayer widget shows the area name.
- Customization, all unlocked: font, font size, text color, background color and opacity, corner radius, which elements show.
- Random ayah: from the whole Quran (changed by Youssef on 2026-12-31), as long as it can be read in the size of the widget. Show surah name and ayah number.

## Phase 3: Adhkar

- Morning, evening, sleep, after prayer, and the rest of Hisn al-Muslim.
- A counter per dhikr, with its source and grading shown under it.
- Now Bar: after the adhan state it can offer "أذكار بعد الصلاة", then morning adhkar after Fajr and evening adhkar after Asr.
- **Hourly dhikr notification** (asked by Youssef on 2026-12-31): one dhikr every hour, 24 hours a day.
  - A local notification: made on the phone, with no internet and no server. The adhkar are stored in the app.
  - The text of the dhikr shows on the lock screen. The phone's own "hide content on the lock screen" setting can still hide it.
  - A normal notification with its own channel, separate from the Now Bar and never promoted, so it does not compete with it.
  - Sound or vibration follows the phone: its ringer mode and Do Not Disturb decide, also at night. No sound setting of our own.
  - A new one replaces the last one, so there is never more than one.
  - It draws from all the adhkar whose authenticity is established (المُثبتة). One graded weak, or without a grading, is left out.
  - Native Kotlin. Its alarm is set by the same single reschedule function, so it comes back after a reboot.
- **Adhkar widget** (asked the same day): a dhikr with its source, for the home screen, and for the lock screen through
  Good Lock like the other widgets. Resized freely, and it changes by itself and with a tap, like the ayah widget.
- Ready-made Hisn al-Muslim JSON files are volunteer work. Check them against the book before use.

## Phase 4: Quran and wird

- Madinah Mushaf style reading, search, resume where he stopped, khatmah tracking, colored bookmarks.
- Riwayah is selectable. Choosing one filters the reciters **and** changes the text. Start with Hafs, then Warsh. Ayah numbering differs between them.
- Wird tied to prayers: 4 pages after each prayer is a khatmah in about 30 days. The Now Bar reminds him.
- Tafsir, selectable: الميسر، السعدي، الطبري، ابن كثير. Suggested additions: البغوي، القرطبي. Download large ones only when chosen. A tafsir entry can cover several ayat.
- **Group wird:** morning and night reminders. The app prepares an image of the page, optionally with the chosen tafsir, and opens the share sheet. Sending is manual.

### Reciters

الحصري، محمد رفعت، عبد الباسط، محمود علي البنا، المنشاوي، بدر التركي، السديس، ماهر المعيقلي، ياسر الدوسري. The list must be easy to extend.

- محمد رفعت: probably not a complete mushaf. Show only the surahs that exist.
- بدر التركي: no source confirmed yet.
- Confirm the source, riwayah and terms of use for each reciter.

## Phase 5: Hadith and fasting

- **Hadith of the day:** from HadeethEnc, stored offline.
- **Check a hadith:** share text from WhatsApp to the app, or type it. The app searches Dorar and shows the text, grading, scholar and source.
- **Fasting:** Monday, Thursday and the white days, with a countdown to Maghrib in the Now Bar.

## Ideas not confirmed yet

Do not build these without asking: qibla, prayer tracking and qada, Ramadan mode, Surah Al-Kahf on Friday.

---

## Rules for religious content

- Never generate, complete, correct or paraphrase Quran, hadith, dhikr or tafsir text. Load it from the source files unchanged.
- Always show the source. Never show a hadith without its grading.
- Keep a checksum of the Quran files and test that the text is unchanged.
- If a source is missing something, show nothing instead of guessing.

## Sources

| Content | Source | Notes |
|---|---|---|
| Quran text (Hafs) | https://tanzil.net/download | Uthmani, matches the Madinah Mushaf. Verbatim copies allowed, changes not allowed, attribution required |
| Text per riwayah | https://quranpedia.net/dumps | Check terms before use |
| Tafsir | https://qul.tarteel.ai | JSON and SQLite downloads. Check that each needed book is available |
| Recitations | https://qurancomplex.gov.sa | Includes complete mushafs per surah and per ayah for some reciters |
| Hadith | https://hadeethenc.com/ar/api-docs | Free, no key, offline storage allowed, credit required, no text changes |
| Hadith check | https://dorar.net/article/389 | `https://dorar.net/dorar_api.json?skey=...`. That page states no limits or terms, so contact them before relying on it |
| Live Updates | https://developer.android.com/develop/ui/views/notifications/live-update | Official rules |
| Samsung extras | https://akexorcist.dev/live-notifications-and-now-bar-in-samsung-one-ui-7-as-developer-en/ | Unofficial, One UI 7 |
| One UI 8.5 findings | https://github.com/tigerduck-app/android-dynamic-island-test | Unofficial |

Dorar also has a newer key-based API. Its terms forbid putting the key inside an app and forbid storing the whole database, so it would need a server. Avoid it for now.

## Open decisions

1. Add البغوي and القرطبي to the tafsir list?
2. Times for the morning and night group wird reminders?
3. Which "not confirmed" ideas are in?
