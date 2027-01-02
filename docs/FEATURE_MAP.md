# Feature Map

A pointer map to find code fast. Update the row when a feature is added or moved.

| Area | Phase | Flutter | Kotlin | Status |
|---|---|---|---|---|
| App shell and theme | 1 | `lib/main.dart`, `lib/home_shell.dart` (the bottom bar), `lib/core/` | `MainActivity.kt` | Written |
| Prayer times and state | 1 | `features/prayer/domain/` (display only) | `prayer/` | Written, unit tested |
| Now Bar notification | 1 | — | `nowbar/` (Samsung keys only in `SamsungExtras.kt`) | One form (ADR-0005). `NowBarService` changes the card when the screen goes on or off. It draws with the widget code: `nowbar/NowBarViews.kt`. The five bars are in `prayer/PrayerStrip.kt`. The closed card was seen on the S25 FE; the rest of its tests are open |
| Day, Gregorian and Hijri date | 2 | `prayer_page.dart`, `settings_page.dart` | `prayer/DayDate.kt`, shown by `widget/PrayerViews.kt` | Written, unit tested. Not seen on a phone |
| Alarms and receivers | 1 | — | `schedule/` (`PrayerRefresher.refresh` is the one update path) | Written |
| Location and area name | 1 | — | `location/` | Written |
| Saved settings | 1 | — | `data/QurbStore.kt` | Written |
| Flutter bridge | 1 | `features/prayer/data/` | `channel/NowBarChannel.kt` | Written |
| Screens: home, settings, Now Bar status | 1 | `features/prayer/presentation/pages/`, the painted sky in `widgets/sky_painter.dart` | — | Written. The new home screen was not seen on a phone |
| Widgets | 2 | `features/widgets/` (the settings screen) | `widget/` (`WidgetKind.kt` lists the kinds, `PrayerViews.kt` builds them, `PrayerArt.kt` draws, `PrayerWidgets.kt` fills the placed ones, `WidgetSettings.kt` is the look of one), `channel/WidgetChannel.kt`, `res/values/sky.xml` | 4x2, ring, list and the settings screen seen on the A27. Pill not seen on a phone. Nothing tested on the S25 FE |
| Ayah widget | 2 | `features/widgets/` (settings), the Tanzil credit in `settings_page.dart` | `quran/` (which ayat fit, the choice by time, reading the files), `data/AyahStore.kt`, `widget/AyahViews.kt` | Written, unit tested. Picks from the whole Quran, and shows linked ayat together (`joined_ayat.txt`). `tool/check_quran.py` compares it with the Madinah Mushaf text. Looked right on the phone, detailed checks open |
| Adhkar | 3 | `features/adhkar/` (`data/adhkar_mapper.dart` joins the book with the Tanzil ayat) | `adhkar/AdhkarProgress.kt`, `channel/AdhkarChannel.kt` | Steps 1 and 2 of [the plan](PHASE_3_PLAN.md) written, unit tested. The text is `assets/adhkar/hisn.json`, made by `tool/build_hisn.py`. `tool/check_hisn.py` decides which chapters are open (`reviewed.json`). Not seen on a phone |
| Adhan notification | Before the rest of 3 | `features/adhan/` | `adhan/AdhanCall.kt`, `adhan/AdhanNotifier.kt`, `adhan/AdhanService.kt`, `adhan/AdhanPlayer.kt`, `adhan/Voice.kt`, `channel/AdhanChannel.kt`, called from `PrayerRefresher.kt` | Steps 1 and 2 of [the plan](ADHAN_PLAN.md) written. Unit tested, partly verified on the phone |
| Friday name, sunrise and Duha | With the adhan | `features/prayer/` (home screen, the checkboxes of it and of the Now Bar), `features/widgets/` (the choice of each widget) | `prayer/ExtraTime.kt`, `prayerName` in `prayer/Prayer.kt`, `PrayerCalculator.extraTimesOf`, `widget/PrayerViews.kt`, `nowbar/NowBarNotifier.kt` | Written, unit tested. The bars looked right on the phone. The Friday name, the Now Bar countdown and the fit in the widgets are not verified |
| Sunrise and Duha notification | With the adhan | `features/adhan/` (the switches) | `adhan/ExtraNotice.kt`, `adhan/ExtraNotifier.kt`, `data/HadithStore.kt`, called from `schedule/PrayerRefresher.kt`. Text: `assets/hadith/duha.json`, written by `tool/build_duha.py` | Written and unit tested, not verified on the phone |
| Virtue of the prayer | With the adhan | `features/hadith/` (the page that a tap opens), pushed by `home_shell.dart`. The switches are in `features/adhan/` | `adhan/Virtue.kt`, `data/HadithStore.kt`, shown by `adhan/AdhanNotifier.kt`, opened through `MainActivity.openHadith` and `channel/HadithChannel.kt`. Text: `assets/hadith/virtue.json`, written by `tool/build_virtue.py` | Written and unit tested, not verified on the phone |
| Hourly dhikr | 3 | The switch in `settings_page.dart` | `adhkar/HourlyDhikr.kt`, `adhkar/HourlyNotifier.kt`, `notice/` (the copy and share buttons of every notification with a text), `data/DhikrStore.kt` and `adhkar/Dhikr.kt` (the established adhkar with the Tanzil ayat), called from `schedule/PrayerRefresher.kt` | Written and unit tested, not verified on the phone |
| Adhkar widget | 3 | `features/widgets/` (settings) | `widget/DhikrViews.kt`. `widget/QuoteViews.kt` draws it and the ayah widget | Written, the choice is unit tested. Not seen on a phone |
| Adhkar button in the Now Bar | 3 | `reading_request_cubit.dart` and `home_shell.dart` open the chapter | `adhkar/AdhkarOffer.kt`, `nowbar/NowBarNotifier.kt`, `MainActivity.openIntent`, `channel/AdhkarChannel.kt` | Written and unit tested. Whether One UI 9 shows the button is not known |
| Quran, wird, tafsir, reciters | 4 | — | — | Not started. The Tanzil files are in `assets/quran/`, checked by `quran/QuranFilesTest.kt`. The ayah widget reads them |
| Hadith and fasting | 5 | — | — | Not started |
| Surah Al-Kahf on Friday | 4 | — | — | Not started |
| Ramadan mode | 5. Its khatmah needs 4 | — | — | Not started |
| Prayer tracking and qada | Its own, after the phone tests | — | — | Not started |
| Qibla | Its own, after the phone tests | — | — | Not started |

Kotlin paths are under `android/app/src/main/kotlin/com/youssef/qurb/`. Flutter paths are under `lib/`.
