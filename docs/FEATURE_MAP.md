# Feature Map

A pointer map to find code fast. Update the row when a feature is added or moved.

| Area | Phase | Flutter | Kotlin | Status |
|---|---|---|---|---|
| App shell and theme | 1 | `lib/main.dart`, `lib/core/` | `MainActivity.kt` | Written |
| Prayer times and state | 1 | `features/prayer/domain/` (display only) | `prayer/` | Written, unit tested |
| Now Bar notification | 1 | — | `nowbar/` (Samsung keys only in `SamsungExtras.kt`) | A, B and C attempt 2 written. C draws with the widget code: `nowbar/NowBarViews.kt`. The five bars are in `prayer/PrayerStrip.kt`. Not tested on the S25 FE |
| Alarms and receivers | 1 | — | `schedule/` (`PrayerRefresher.refresh` is the one update path) | Written |
| Location and area name | 1 | — | `location/` | Written |
| Saved settings | 1 | — | `data/QurbStore.kt` | Written |
| Flutter bridge | 1 | `features/prayer/data/` | `channel/NowBarChannel.kt` | Written |
| Screens: home, settings, Now Bar test | 1 | `features/prayer/presentation/pages/` | — | Written |
| Widgets | 2 | `features/widgets/` (the settings screen) | `widget/` (`WidgetKind.kt` lists the kinds, `PrayerViews.kt` builds them, `PrayerArt.kt` draws, `PrayerWidgets.kt` fills the placed ones, `WidgetSettings.kt` is the look of one), `channel/WidgetChannel.kt`, `res/values/sky.xml` | 4x2, ring, list and the settings screen seen on the A27. Pill not seen on a phone. Nothing tested on the S25 FE |
| Adhkar | 3 | — | — | Not started |
| Quran, wird, tafsir, reciters | 4 | — | — | Not started |
| Hadith and fasting | 5 | — | — | Not started |

Kotlin paths are under `android/app/src/main/kotlin/com/youssef/qurb/`. Flutter paths are under `lib/`.
