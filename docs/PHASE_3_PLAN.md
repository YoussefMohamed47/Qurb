# Phase 3 plan: adhkar

**Status: Youssef approved step 1, with the recommended choices, on 2026-12-31. The text file, its script and its tests are written.
All 132 chapters are open since 2027-01-02, when he had the misprints of 13 and 14 corrected: [ADHKAR_REVIEW.md](ADHKAR_REVIEW.md). He approved step 2 the same day: the screens are written. Steps 3 to 5 (hourly notification, widget, Now Bar button) are written too, one after the other at his request, with the phone tests at the end. On the phone, only saving the counter is confirmed.** Requirements: "Phase 3" in
[PRD.md](PRD.md). The Phase 1 and 2 phone tests are still open.

## What it does

| Part | Shows |
|---|---|
| Adhkar screens | The chapters of Hisn al-Muslim. Morning, evening, sleep and after prayer come first. Each dhikr has a counter, with its source and grading under it |
| Hourly notification | One dhikr every hour, day and night, replacing the last one |
| Widget | A dhikr with its source. Changes by itself and with a tap |
| Now Bar | Offers the after-prayer, morning or evening adhkar, without hiding the next prayer |

## The source

**Proposed: Hisn al-Muslim by Said al-Qahtani, 42nd edition (1436 AH, 2015).** Checked on 2026-12-31 in a
[scan of it](https://archive.org/download/7sn-muslem/7sn_muslem.pdf):

- **Permission** (page 3): rights are reserved, except for whoever prints and distributes it for free, without removing, adding
  or changing anything, with "وقف لله تعالى" on the cover. It speaks of printing. Using it for a free app and a public
  repo is our reading of it, so Youssef has to agree to that reading.
- **Source and grading:** the footnotes give the hadith books and numbers, and often who graded it. Only pages 59 to 61 were
  read, so how many adhkar have no grading is not known yet.
- The adhkar are numbered, and the repeat count is printed after the dhikr.

The scan has no usable text, so the text must come from a file and then be compared with the scan:

| File | Text | Count | Footnotes | Terms |
|---|---|---|---|---|
| [hisnmuslim.com](https://www.hisnmuslim.com/api/ar/husn_ar.json) | 132 chapters | Yes | No | None found |
| [Adhkar-json](https://github.com/rn0x/Adhkar-json) | 132 chapters | Yes | No | "No licence", free for any use |
| [hisn_almuslim_json](https://github.com/rn0x/hisn_almuslim_json) | About 97 chapters | Inside the text | Yes, not matched to each dhikr | No licence |
| [Shamela 31307](https://shamela.ws/book/31307) | 132 chapters, pages as in print | Not checked | Not checked | None stated for the book |

**Chosen in step 1: Shamela** ([ADR-0004](adr/0004-hisn-al-muslim-text.md)). It has all 267 adhkar with their footnotes. In 250 of them the words are
the same as in Adhkar-json.

[HadeethEnc](https://hadeethenc.com/ar/api-docs) has a grading field and clear terms, but it holds whole hadiths, without repeat
counts, and only some of the adhkar. It stays the source for Phase 5, and can help to check a grading.

## Rules for the text

- One file, `assets/adhkar/hisn.json`: chapter, number in the book, text, count, footnote, grading. A script makes it from the
  source file. Nothing is typed from memory, and nothing is corrected by hand without the page of the book.
- A checksum test, as for the Quran files.
- **Grading** has five values in the file, and the weakest footnote decides:
  - `sahihayn` (126): the source is al-Bukhari's or Muslim's Sahih;
  - `graded` (69): the footnote says that it was graded sahih or hasan;
  - `dorar` (53): the footnote only points to a book such as Sahih al-Tirmidhi by al-Albani, and Dorar has his verdict, sahih or hasan;
  - `listed` (4): the same footnote, but Dorar did not confirm it;
  - `none` (15): no grading. No footnote calls a dhikr weak.
- "Established" means `sahihayn`, `graded` or `dorar`.
- The screens show the footnote as printed. Where it has no grading, they say so. The hourly notification and the widget use only "established".
- **Quran inside the adhkar** (such as Ayat al-Kursi) is shown from the Tanzil file by its reference, so the app has one Quran text (ADR-0002). Six adhkar
  say only a part of an ayah: the file holds its first and last word, and a test compares the words with those of the book.
- A chapter is closed until it matches the approved Word file (`tool/check_hisn.py`), or Youssef has compared it with the book (ADR-0004).
  The open ones are in `assets/adhkar/reviewed.json`, the one list for Flutter and Kotlin.

## How

- **Reading:** Kotlin reads the file for the notification, widget and Now Bar, without Flutter. Flutter reads the same file for the screens.
- **Counter:** a tap anywhere on the card counts down, with a light vibration, and moves on at zero. Progress is saved through the
  channel and starts again the next day. The book has one chapter for the morning and the evening. The app shows it twice and counts each by itself.
  The buttons beside the counter skip a dhikr or go back, and a skipped one comes again before the chapter ends.
- **Hourly notification:** a new alarm, set only by `PrayerRefresher.refresh`, at the start of each local hour. Which dhikr shows is a pure
  function of the hour, as in `passageAt`. It uses the one exact alarm, set to whichever comes first. An hour that began 5 minutes ago or more gets none. The last posted hour is saved, so another refresh in the same hour does not alert again.
  It does not depend on the location. It has its own channel and ID, is never promoted, and can be turned off in the settings.
- **Widget:** a new `WidgetKind`. The drawing code of the ayah widget (`AyahViews.kt`) becomes shared by both.
- **Now Bar:** the pill and its countdown do not change. The offer is a button on the notification, which opens the right chapter.
  It sets no alarm: the 5-minute refresh shows and removes it, so it can be some minutes late. After-prayer adhkar that are finished start again.
  Whether One UI 9 shows the button in the open Now Bar is **not known** and needs the phone.
- **Navigation:** the bottom bar left out in Phase 2 comes now, with two items: home and adhkar.
- No new package.

## Work, in order

Each step ends with a **stop** for Youssef. The adhan notification ("Adhan notification" in [PRD.md](PRD.md)) comes before step 3, as he
asked on 2026-12-31. It is a feature of its own, with its own plan.

1. **The text.** Choose the file, write the script, the checksum and the tests, and count the adhkar without a grading. Then ADR-0004 for the
   source. Youssef compares the first chapters with the book: morning and evening, sleep, after prayer.
2. **The screens:** chapter list, reading with the counter, bottom navigation.
3. **The hourly notification**, with its switch in the settings.
4. **The widget.**
5. **The Now Bar offer.** Last, because it touches the top priority. If it makes the Now Bar less stable, it is removed.
6. The rest of the chapters, as Youssef reviews them.

## Tests

- The file matches its checksum. Each dhikr has a text, a number, a count of at least 1 and a footnote. No number is missing or repeated.
- Every Quran reference exists in the Tanzil file.
- A weak or ungraded dhikr never reaches the notification or the widget. Neither does a chapter that is not reviewed.
- The same hour gives the same dhikr, and a second refresh in that hour posts nothing.
- The next hour is right across midnight, a time zone change and a clock change.
- The morning, evening and after-prayer offers start and end at the right times.
- The counter stops at zero, is kept when the app closes, and starts again the next day.

## Limits

- 24 alarms a day wake the phone. The battery check of Phase 1 has to be repeated with them on.
- A long dhikr is cut on the closed notification, and opens in full. The widget never cuts one: it picks only what fits its size.

## Decisions for Youssef

1. **The source:** the 42nd edition, and the reading of its permission above. Recommended: yes.
2. **Which adhkar come every hour?** The PRD says all the established ones. Many belong to one occasion, such as entering the toilet, a
   funeral or travel, and would be out of place at a random hour. Recommended: only general ones (tasbih, istighfar, prayers upon the
   Prophet, general duas), from chapters that Youssef picks. The widget uses the same list.
3. **When does the after-prayer offer show?** Recommended: from 15 to 60 minutes after the adhan. Morning adhkar then show until
   sunrise, and evening adhkar until Maghrib.
4. **Start the code before the S25 FE tests?** Recommended: step 1 only, since it has nothing to test on the phone.
5. **Do the `listed` adhkar count as established?** Those books hold what al-Albani judged sound, but the footnote does not say it in words.
   Decided on 2027-01-02: only those that Dorar confirms, which are 53 of the 57.
6. **What does the app show for the two misprints of the book**, in adhkar 20 and 21? Decided on 2027-01-02: the corrected words.
   See [ADHKAR_REVIEW.md](ADHKAR_REVIEW.md).

Decisions 1, 3 and 4 were taken as recommended. For decision 2 Youssef chose **all chapters** on 2026-12-31: the established adhkar of the open ones (195 then, 248 since 2027-01-02), each
with the title of its chapter. Eight longer than 300 letters are left out of the notification, because an open notification shows only some lines. Where the two editions differ, the file follows the 42nd (ADR-0004).
