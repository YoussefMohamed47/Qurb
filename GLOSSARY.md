# Glossary

Use these names in code and docs.

| Term | Meaning | Name in code |
|---|---|---|
| Now Bar | Samsung's pill on the lock screen and in the status area | `nowbar` |
| Live Update | Android's official promoted ongoing notification | `LiveUpdate` |
| Promoted | The system accepted the notification as a Live Update (`FLAG_PROMOTED_ONGOING`) | `promoted` |
| Samsung extras | Undocumented `android.ongoingActivityNoti.*` notification keys | `SamsungExtras` |
| Variant A / B / C | The three notification types compared in Phase 1 | `NowBarVariant` |
| Prayer | One of the five: Fajr, Dhuhr, Asr, Maghrib, Isha. Sunrise is not a prayer | `Prayer` |
| Adhan time | The moment a prayer's time begins | `adhanTime` |
| Countdown state | Waiting for the next prayer | `Countdown` |
| Adhan state | About 10 minutes from the adhan time, showing "حان الآن وقت ..." | `AdhanNow` |
| Rollover | After Isha, the next prayer is tomorrow's Fajr | `rollover` |
| Method | The angles used to calculate Fajr and Isha. Default: Egyptian (19.5 / 17.5) | `CalculationMethod` |
| Offset | Minutes added to or taken from one prayer's calculated time | `offsetMinutes` |
| Area name | The readable place name shown to the user: the area, then its city | `areaName` |
| Meaningful move | A move large enough to recalculate the times (value set in the phase plan) | `significantMove` |
| Widget style | One of sky, glass, one colour, text only | `WidgetStyle` |
| Widget kind | One of full, ring, pill, list | `WidgetKind` |
| Wird | A fixed daily portion of Quran | `wird` |
| Khatmah | One full reading of the Quran | `khatmah` |
| Riwayah | A transmitted reading, such as Hafs or Warsh. Ayah numbering can differ | `riwayah` |
| Grading | A scholar's judgement of a hadith's authenticity | `grading` |
