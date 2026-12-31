# Phase 2, step 5: the ayah widget

**Status: approved by Youssef on 2026-12-31 and written the same day. Youssef saw it on the phone and it looks right; the detailed checks are open. On the same day he replaced
the list of 42 chosen ayat with the whole Quran: the widget picks from all of it.** Requirements: "Phase 2" in [PRD.md](PRD.md).

## What it does

- One new widget, "آية". It is placed at 4x2 and can be made as small as 2x2.
- It shows a whole ayah, with the surah name and ayah number under it. These two cannot be hidden: the source is always shown.
- The ayah changes about every 5 minutes (Youssef's choice, 2026-12-31), in a mixed order that goes through all its ayat
  before it repeats. While the phone sleeps it does not change; it catches up when the phone wakes, so some ayat are skipped.
- Any size from 2x2 up (asked by Youssef on 2026-12-31). The text grows with the widget, up to twice its size.
- An ayah that the next one completes is shown with it, as one passage, such as 107:4 to 107:7 (asked by Youssef on 2026-12-31). Each ayah then
  ends with its number, and the source names the first and the last. 1,117 ayat are joined this way, by the mark "لا" (do not stop
  here) at their end in the IndoPak text on quran.com. The mark does not catch every case.
- Nothing is ever cut, so the length must suit the widget: about 5,700 of the 6,236 ayat at 4x2, about 3,500 at 2x2, and all of them in
  a large widget. The letters stay at about 15 sp or more (measured with the font, not seen on a phone).
- Three ayat are never shown, 12:11, 17:7 and 52:37, nor the passages they are in: one sign in each differs from the Madinah Mushaf text (ADR-0002).
- The four styles, text size, text colour, background, transparency and corners work as in the other widgets.
- A tap shows the next ayah, on that widget only (asked by Youssef on 2026-12-31). The timer keeps running. So a tap
  does not open the app, as it does on the other widgets.

## How

- **Text:** the two Tanzil files are packed with the app, and Kotlin reads them without Flutter, as it does the fonts.
  The text is shown as it is in the file, with its pause marks and signs. Only the basmala that the file puts before the first
  ayah of a surah is left out.
- **Which ayat belong together:** `assets/quran/joined_ayat.txt` has only their numbers. `tool/build_joined_ayat.py` makes it.
- **Which ayah:** a pure function of the time and the number of taps, one step per 5 minutes or tap, so it is right after a reboot and testable.
  No new alarm: it changes on the 5-minute refresh that already moves the bars and never wakes the phone. Android may
  run that refresh late, so 5 minutes is a target and not a guarantee.
- **Drawing:** the ayah is drawn to a picture, on several lines, in Amiri Bold. That font has every character in the file.
  Whether the marks sit correctly has to be seen on the phone. The widget offers no other font.
- **No place yet:** the prayer widgets show "no place" then. This one still shows an ayah, on one fixed colour.
  Today the 5-minute refresh stops when the place is unknown, so it has to keep running while an ayah widget is placed.
- **Unreadable file or missing ayah:** the widget shows no ayah, never a guess.
- **Credit:** the settings page names Tanzil and links to tanzil.net, which its terms require.
- No new package.

## Work, in order

1. `quran/`: read the ayat and surah names, which of them fit, and the choice by time.
2. `widget/`: the new kind, its provider, layout and drawing, and the case without a place.
3. Flutter: the new kind in the widget settings, without the font and "what shows" options, and the Tanzil credit.
4. Docs: Feature Map, glossary, design, test log. Then **stop** for the phone test.

## Tests

- The text that is read equals the line in the file, character by character. Only the basmala is removed, and only before a surah.
- The same 5 minutes give the same ayah, the next 5 give another, and a full round has every ayah once.
- The passages are the whole Quran in its order, and none crosses to another surah.
- A longer ayah waits for a larger widget, and the largest has them all.
- The text grows with the widget and stops at twice its size.
- Saved widget settings are still read correctly. The settings page hides the font option for this kind.
- `tool/check_quran.py` compares the whole text with the Madinah Mushaf text. It is run by hand.

## Needed from Youssef

**The phone test**, in [DEVICE_TEST_LOG.md](DEVICE_TEST_LOG.md).
