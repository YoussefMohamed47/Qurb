# Phase 2 plan: widgets

**Status: Youssef asked to start on 2026-12-31, while the Phase 1 phone tests are still open, and moved all
S25 FE tests to the end. Steps 1 to 4 are written. The 4x2, ring and list widgets were seen on the A27, before
step 3 changed their code. The settings screen was seen on the A27. The pill was not seen on any phone. Step 4 is written and
was not seen on any phone. Step 5 is written, but shows no ayah until
Youssef has reviewed its list.** The risk: if LockStar does not run the countdown, these sizes change.
Requirements: "Phase 2" in [PRD.md](PRD.md). Drawings: the row "الشكل
الجديد والويدجتس" in the [design](https://claude.ai/artifact/71HaVPbixudZDm8LCQkorT).

## Still open from Phase 1

These are still needed on the phone, in [DEVICE_TEST_LOG.md](DEVICE_TEST_LOG.md): the open checks of
the adopted Now Bar, a full day through all five prayers, a reboot, a comparison with a trusted timetable, and battery.

## Widgets

| Widget | Size | Shows |
|---|---|---|
| Prayer, full | 4x2 | Next prayer, countdown, area, five prayers with bars |
| Prayer, ring | 2x2 | Next prayer and countdown in a ring that fills |
| Prayer, pill | 4x1 | Next prayer, countdown, background that fills |
| Prayer, list | 2x3 | The five times |
| Ayah | 4x2 down to 2x2 | A short ayah, surah name and ayah number |

Four styles: sky, glass, one colour, text only. Each placed widget keeps its own settings: style, font, font
size, text colour, background colour and opacity, corner radius, and which elements show.

## How

- **Lock screen:** LockStar in Good Lock places normal home screen widgets, so there is no separate lock
  screen widget. Text only and glass are made for it.
- **Native:** `AppWidgetProvider` with `RemoteViews`, no new package. Everything works without Flutter.
- **Lettering:** a widget cannot load our fonts, so names and the sky are drawn to a picture in Kotlin. The
  countdown is the system chronometer, so it keeps the phone's font.
- **Updates:** `PrayerRefresher.refresh` also updates the widgets. No new alarm.
- **Settings screen:** Flutter, through the `qurb/widgets` channel. Its preview is a picture drawn by the same
  Kotlin code as the widget, so there is no second drawing in Flutter. A change shows on the widget after "حفظ".

## Limits

- Android lets no widget blur the wallpaper behind it. "Glass" is a see-through dark layer with a light edge.
- Bars and the ring move about every 5 to 15 minutes. The countdown moves every second.
- Not known until tested on the phone: whether LockStar shows the countdown running, and how often it
  redraws a widget.

- The settings screen offers Amiri and IBM Plex Sans Arabic. The drawing also shows Scheherazade New and Noto
  Kufi Arabic: their files are not in the repo. The drawing's one "التاريخ" chip became three, see below.

## The date

Youssef asked for it on 2026-12-31: the day, the Gregorian date and the Hijri date, in Amiri, in the 4x2 widget and on
the app's home screen. He can show or hide each of the three, per widget and for the home screen. It is part of these
two features, not a new one. It is not in the Now Bar.

- The text is made in Kotlin only (`DayDate.kt`), with Android's own Umm al-Qura calendar, so no new package.
- The settings page moves the Hijri date by up to two days, for the widgets and the home screen together.
- The day changes at midnight, not at Maghrib. The widget follows with its next redraw, so a few minutes later, or
  when the phone wakes.
- A 4x2 widget lower than 150 dp does not show the date: there is no room under the five prayers.

## The app's home screen (step 4)

- Drawn from "الرئيسية، شكل جديد". Its sky is painted in Flutter, with a copy of the colours and the skyline of the
  widgets. A test fails if the copies differ.
- The bars come from the same Kotlin function as the widgets, so after Isha the page shows the coming day. While the
  app is open it asks Kotlin again every minute.
- The drawing's bottom navigation was left out: Quran, adhkar and hadith do not exist yet. Settings opens from an
  icon at the top. Add the navigation in Phase 3.

## Steps

1. Sky drawing and lettering in Kotlin, with the 4x2 widget. **Stop**, test on home and lock screen.
2. The other prayer sizes.
3. The settings screen.
4. The new look for the app's home screen, and the date.
5. Ayah widget, written. The Tanzil files ([ADR-0002](adr/0002-tanzil-quran-text.md)) are in `assets/quran/` with a checksum
   test. It still needs the comparison with a printed mushaf, and a verse list Youssef has reviewed.
   No ayah is typed by hand. Plan and list: [AYAH_WIDGET_PLAN.md](AYAH_WIDGET_PLAN.md).
