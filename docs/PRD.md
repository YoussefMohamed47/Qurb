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
- Use precise location from Wi-Fi and cell towers. The app never turns the GPS on. Needs `ACCESS_FINE_LOCATION`,
  `ACCESS_COARSE_LOCATION` and `ACCESS_BACKGROUND_LOCATION`. Changed from approximate on 2026-12-31: Android gives the
  middle of a 2 km square, and the area name was wrong. With only approximate allowed, the times still work.
- Recalculate and update the area name only after a meaningful move (1 km), or when the user taps "تحديث".
  The message then says what really happened: updated, unchanged, or no name found.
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
  - A "نسخ" button copies the dhikr with its source and grading (asked by Youssef on 2026-12-31), and a "مشاركة" button shares
    the same text through the phone's own list of apps (2027-01-02).
  - It draws from all the adhkar whose authenticity is established (المُثبتة). One graded weak, or without a grading, is left out.
    Asked again on 2026-12-31 which chapters to use, Youssef chose all of them. So the title of the chapter always shows with the dhikr.
  - Native Kotlin. Its alarm is set by the same single reschedule function, so it comes back after a reboot.
- **Adhkar widget** (asked the same day): a dhikr with its source, for the home screen, and for the lock screen through
  Good Lock like the other widgets. Resized freely, and it changes by itself and with a tap, like the ayah widget.
- Ready-made Hisn al-Muslim JSON files are volunteer work. Check them against the book before use.

## Adhan notification (before the rest of Phase 3)

Asked by Youssef on 2026-12-31. A feature of its own, built before the hourly dhikr notification.

- A notification at each of the five adhan times, with the voice of a muezzin.
- Only with the user's permission: Android's notification permission, and a switch in the settings for each of the five prayers.
  Sunrise and Duha never have an adhan, so they have no switch.
- The user picks the muezzin from a list. One choice in it is **random**: each adhan then picks a muezzin from the list.
- **Fajr has its own recording**, because its adhan has words that the others do not (Youssef, 2026-12-31). At Fajr only a Fajr
  recording sounds, also with random. A muezzin without one gets a substitute Fajr recording, never the normal adhan.
- The adhan sounds only when the phone's sound is on. On silent, vibrate or Do Not Disturb there is no adhan sound, and the
  notification still shows.
- It has its own channel, separate from the Now Bar and never promoted. The Now Bar notification stays silent and does not change.
- Native Kotlin, without Flutter. It uses the adhan alarm that `PrayerRefresher.refresh` already sets, so no new alarm. It must
  sound once for each adhan, however many times the refresh runs, and not for an adhan that is long past.
- Android fixes a channel's sound when the channel is created, so the way to change or mix the voices is chosen in the plan.
- **The recordings:** only ones whose terms allow this use, because the repo is public. Before the code, Youssef gets a list of
  sources with their terms and picks from it. Name the muezzin and the source in the app.
- He wants known sheikhs from Saudi Arabia and Egypt, and chose on 2026-12-31 to use **licensed recordings only**. The search that day
  found recordings of them, but none with a clear licence. Five open recordings wait for him to listen:
  [Amman](https://freesound.org/people/HashOil/sounds/534968) (CC0),
  ["Beautiful adhan"](https://commons.wikimedia.org/w/index.php?curid=117597882) (CC0),
  [Aaqib Azeez](https://commons.wikimedia.org/w/index.php?curid=115452034) (CC0),
  [the Prophet's Mosque](https://commons.wikimedia.org/w/index.php?curid=36228984) (CC BY 3.0) and
  [Al Ain](https://freesound.org/people/Agim/sounds/417865) (CC0). The licence is the recorder's or uploader's, not shown to be the muezzin's.
- For now the recordings come from Islamweb, for personal use only and outside git (Youssef, 2026-12-31). They are replaced by
  licensed ones before any publishing. See [ADHAN_PLAN.md](ADHAN_PLAN.md).

To decide in its plan:

1. Which recording is the substitute at Fajr?
2. The full adhan, or a short one? How is it stopped: a button, dismissing the notification, or the volume keys?
3. How late may an alarm be and still sound?

## Friday, sunrise and Duha (with the adhan notification)

Asked by Youssef on 2026-12-31. Part of the prayer times.

- On Friday, Dhuhr is shown as الجمعة everywhere: the Now Bar, the widgets, the app and the adhan notification. Its time does not change.
- Sunrise and Duha can be shown, each with its own checkbox, on the home screen and in **all** the prayer widgets. Off until chosen.
- Each has a bar like the prayers, wherever the prayers have one: sunrise fills from Fajr, and Duha from sunrise, or from Fajr when
  sunrise is not chosen (Youssef, 2026-12-31).
- They never have an adhan or the "حان الآن وقت" state.
- **Each has a notification of its own, without an adhan** (Youssef, 2026-12-31, this replaces "no notification"), with the phone's
  normal notification sound. Each has a switch in the "الأذان" page, on at first, and does not depend on the checkboxes above.
  - The sunrise one names the time only: HadeethEnc 10562 and 3081 forbid prayer while the sun rises, so it must not invite to it.
  - The Duha one shows a hadith with its source and grading, unchanged from HadeethEnc. The two take turns by day: 4538 (متفق عليه،
    صحيح) and 65720 (رواه الحاكم، حسن), approved by Youssef on 2026-12-31. A new text needs his approval first.
- **In the Now Bar too, and its countdown counts to them** (Youssef, 2026-12-31): after Fajr to sunrise, then to Duha, then to Dhuhr.
  It has its own two checkboxes, off until chosen. The home screen and the widgets keep counting to the next prayer.
- Duha starts 25 minutes after sunrise, a fixed number, and its end is not shown. The number is from a search summary of
  [Dar al-Ifta](https://www.dar-alifta.org/ar/fatwa/details/19998/%D8%A8%D9%8A%D8%A7%D9%86-%D8%A7%D9%88%D9%84-%D9%88%D9%82%D8%AA-%D8%B5%D9%84%D8%A7%D8%A9-%D8%A7%D9%84%D8%B6%D8%AD%D9%89-%D9%88%D8%A7%D8%AE%D8%B1%D9%87-%D9%81%D9%8A-%D9%85%D8%B5%D8%B1). The fatwa page itself was not opened.
- Small widgets, as proposed: the pill shows both on two small lines. The ring shows one line, sunrise until it comes and then Duha.
  A pill too narrow for its font size leaves them out, so the name and the countdown stay whole.

## Virtue of the prayer (with the adhan notification)

Asked by Youssef on 2026-12-31. A feature of its own, shown first in the adhan notification.

- At each adhan, one random text, above all about the virtue of that prayer. It comes from two sources:
  - hadiths from HadeethEnc, which has categories for the virtue of prayer, of Friday prayer, and Duha;
  - adhkar of Hisn al-Muslim that are already in the app, only from open chapters.
- The closed notification shows the hadith itself, with its grading beside the app name. Before 2027-01-02 it only said that there is one.
- "نسخ" and "مشاركة" on every notification with a hadith, the Duha one too. A tap on it opens the whole hadith in the app, with
  its source, its grading and the same two buttons (asked by Youssef on 2027-01-02).
- Always with its source and grading. One graded weak, or without a grading, is left out.
- The texts come from the source files unchanged. Youssef reviews the list and which prayer each one belongs to. A prayer without a
  text of its own gets a general one about prayer.
- Youssef asked on 2026-12-31 to have the 13 hadiths checked against a trusted source instead of reading them himself. All 13 were found in Dorar
  with the same words, graded sahih: twelve in al-Bukhari or Muslim, and one (65412) graded by al-Albani. See [VIRTUE_REVIEW.md](VIRTUE_REVIEW.md).
- Only hadiths for now. No dhikr of Hisn al-Muslim was picked for it.
- It still shows when the adhan of that prayer is switched off, as a notification without a sound (Youssef, 2027-01-02). The "الأذان" page
  has a switch for the hadith of each prayer, apart from the switches of the adhan. With both off nothing comes.

## Phase 4: Quran and wird

- Madinah Mushaf style reading, search, resume where he stopped, khatmah tracking, colored bookmarks.
  Opening an ayah from the search or from a bookmark does not move the place where he stopped. Turning the page from there does.
- Riwayah is selectable. Choosing one filters the reciters **and** changes the text. Start with Hafs, then Warsh. Ayah numbering differs between them.
- Wird tied to prayers: 4 pages after each prayer is a khatmah in about 30 days. The Now Bar reminds him.
- Tafsir, selectable: الميسر، السعدي، الطبري، ابن كثير، البغوي، القرطبي (the last two confirmed by Youssef on 2027-01-02). Download large ones only when chosen. A tafsir entry can cover several ayat.
- **Group wird:** morning and night reminders. The app prepares an image of the page, optionally with the chosen tafsir, and opens the share sheet. Sending is manual.
  - **The text sent with the page** (asked by Youssef on 2026-12-31). The page and surah are the ones he is on:

    ```
    الورد اليومي :
    صفحة رقم (الصفحة) من سورة (السورة)
    ```

    One more last line, `وسورة الكهف`, is added on Friday only, from that day's Fajr until that day's Dhuhr (Youssef, 2027-01-02). It is not there
    before Fajr, nor from Dhuhr on. The times are the ones that the app calculates. When the page itself is from Al-Kahf, the line is left out,
    so its name is not there twice.
  - The share button on the page offers two choices (Youssef, 2027-01-02): "الصورة بس" and "الصورة مع نص الورد".
  - **The text sent with the tafsir.** The heading comes first, then the tafsir as it is in its source:

    ```
    التفسير (النوع المختار) من صفحة رقم (الصفحة) من المصحف الشريف :
    (التفسير)
    ```
  - When the page has more than one surah, all are named (Youssef, 2027-01-02). Each one after the first is on a new line that starts with "و":

    ```
    صفحة رقم (الصفحة) من سورة (السورة الأولى)
    وسورة (السورة الثانية)
    ```
  - The user decides, nothing is fixed (Youssef, 2027-01-02): he can write freely, with a hint text in the field, or tick checkboxes
    while sharing. He said this when asked about the times of the morning and night reminders, so the plan of Phase 4 has to confirm how it
    applies to the times and to the text.

### Reciters

الحصري، محمد رفعت، عبد الباسط، محمود علي البنا، المنشاوي، بدر التركي، السديس، ماهر المعيقلي، ياسر الدوسري. The list must be easy to extend.

- محمد رفعت: probably not a complete mushaf. Show only the surahs that exist.
- بدر التركي: a complete recitation was found on MP3Quran on 2027-01-02. See [PHASE_4_PLAN.md](PHASE_4_PLAN.md).
- Confirm the source, riwayah and terms of use for each reciter.

## Phase 5: Hadith and fasting

- **Hadith of the day:** from HadeethEnc, stored offline.
- **Check a hadith:** share text from WhatsApp to the app, or type it. The app searches Dorar and shows the text, grading, scholar and source.
- **Fasting:** Monday, Thursday and the white days, with a countdown to Maghrib in the Now Bar.

## Ramadan mode

Confirmed by Youssef on 2027-01-02, as part of Phase 5, whose fasting part has the countdown to Maghrib. Youssef chose this after
hearing that Ramadan of 2027, expected around 8 February, would then probably be missed.

- It starts and ends by itself with the Hijri date, including the Hijri adjustment in the settings.
- The Now Bar counts to Maghrib as the iftar, and to Fajr as the end of suhoor.
- A suhoor reminder.
- A wird for one khatmah in the month. It needs the wird of Phase 4.

To decide in its plan: the time of the suhoor reminder, its sound, and the words shown in the Now Bar.

## Qibla

Confirmed by Youssef on 2027-01-02. The details are proposed, and its plan confirms them. A feature of its own, after the phone tests.

- A page that shows the direction of the qibla with the phone's compass, from the saved location. It works without internet.
- The direction is calculated in Kotlin, like the prayer times. No new package.
- It says so when the compass is not accurate or needs calibration, instead of showing a wrong direction.

## Surah Al-Kahf on Friday

Confirmed by Youssef on 2027-01-02. The details are proposed, and its plan confirms them. With Phase 4, because it opens the surah in the
reading page.

- A reminder on Friday, with a switch in the settings. A tap opens the surah.
- Reading it is apart from the wird: it does not move the place where the khatmah stopped.
- Any hadith shown with it comes from a source file, with its source and grading, and needs Youssef's approval first.
- The line `وسورة الكهف` in the text of the group wird stays as it is, in Phase 4.

To decide in its plan: the time of the reminder.

## Ideas not confirmed yet

A new or postponed idea stays here until Youssef confirms it. Do not build one without asking.

### Prayer tracking and qada

**Postponed by Youssef (asked on 2027-01-02, after confirming it the same day).** It has no date, and is not built until he asks for it again.

- After each adhan the user marks the prayer as prayed, in the app or with a button on the notification.
- A view of the week and of the month: what was prayed and what was missed.
- A prayer that was not marked stays **"مش متسجلة"**. It never counts as missed by itself, so forgetting to mark it adds no qada.
- A prayer marked as missed is added to the qada counter. The counter goes down with each qada prayer, and an older number
  can be typed in.
- Native storage, so that the button works without Flutter.

To decide in its plan: which notification has the button, beside the buttons that are there already, and whether the qada
counter is one number or one for each prayer. A button must not make the Now Bar less stable.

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

1. The open questions under "Adhan notification".
