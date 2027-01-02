# Glossary

Use these names in code and docs.

| Term | Meaning | Name in code |
|---|---|---|
| Now Bar | Samsung's pill on the lock screen and in the status area | `nowbar` |
| Live Update | Android's official promoted ongoing notification | `LiveUpdate` |
| Promoted | The system accepted the notification as a Live Update (`FLAG_PROMOTED_ONGOING`) | `promoted` |
| Samsung extras | Undocumented `android.ongoingActivityNoti.*` notification keys | `SamsungExtras` |
| Variant A / B / C / D | The four notification types compared in Phase 1. D was adopted and the others were removed (ADR-0003) | `SamsungExtras.customViews` |
| Prayer | One of the five: Fajr, Dhuhr, Asr, Maghrib, Isha. Sunrise and Duha are not in it | `Prayer` |
| Jumuah | The name shown for Dhuhr on Friday, الجمعة | `isJumuah` |
| Extra time | Sunrise or Duha: a time the user can choose to see, without an adhan | `ExtraTime` |
| Virtue text | A hadith or dhikr about the prayer, shown at its adhan | `virtue` |
| Adhan time | The moment a prayer's time begins | `adhanTime` |
| Countdown state | Waiting for the next prayer | `Countdown` |
| Adhan state | About 10 minutes from the adhan time, showing "حان الآن وقت ..." | `AdhanNow` |
| Adhan notification | The normal notification at the adhan time, with the voice of a muezzin. Not part of the Now Bar | `adhan` |
| Muezzin | The voice of the adhan. The user picks one, or random | `muezzin` |
| Rollover | After Isha, the next prayer is tomorrow's Fajr | `rollover` |
| Method | The angles used to calculate Fajr and Isha. Default: Egyptian (19.5 / 17.5) | `CalculationMethod` |
| Offset | Minutes added to or taken from one prayer's calculated time | `offsetMinutes` |
| Area name | The readable place name shown to the user: the area, then its city | `areaName` |
| Meaningful move | A move large enough to recalculate the times (value set in the phase plan) | `significantMove` |
| Hijri date | The calculated Umm al-Qura date. It changes at midnight | `DatePart.HIJRI` |
| Hijri adjustment | Days, from -2 to 2, added to the calculated Hijri date to match the local moon sighting | `hijriAdjustment` |
| Widget style | One of sky, glass, one colour, text only | `WidgetStyle` |
| Widget kind | One of full, ring, pill, list, ayah | `WidgetKind` |
| Ayah reference | Surah and ayah number, such as 2:152. The code holds these, never the text | `AyahRef` |
| Hourly dhikr | The normal notification with one dhikr every hour. Not part of the Now Bar | `hourlyDhikr` |
| Listed | A dhikr whose footnote only points to a book of sound hadiths, without a grading in words | `listed` |
| Wird | A fixed daily portion of Quran | `wird` |
| Khatmah | One full reading of the Quran | `khatmah` |
| Mushaf page | One of the 604 pages of the Madinah Mushaf (1421H print), with its 15 lines | `MushafPage` |
| Tafsir entry | One text of a tafsir, for one ayah or for several. In a downloaded book it is one printed page | `TafsirText` |
| Bookmark | An ayah that the user marked with one of four colours. Not the reading place, which moves by itself | `Bookmark` |
| Reading place | The ayah where the user stopped reading, with its riwayah | `ReadingPlace` |
| Prayer record | What the user marked for one prayer: prayed, missed, or not recorded. Not recorded is never counted as missed | `prayerRecord` |
| Qada | Missed prayers that are still to be made up, kept as a counter | `qada` |
| Qibla | The direction of the Kaaba from the user's place | `qibla` |
| Ramadan mode | What changes by itself during Ramadan: the countdowns to iftar and the end of suhoor, a reminder and a wird | `ramadanMode` |
| Riwayah | A transmitted reading, such as Hafs or Warsh. Ayah numbering can differ | `riwayah` |
| Grading | A scholar's judgement of a hadith's authenticity | `grading` |
