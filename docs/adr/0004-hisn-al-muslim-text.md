# ADR-0004: Hisn al-Muslim is the source of the adhkar

**Accepted by Youssef on 2026-12-31**, with step 1 of the [Phase 3 plan](../PHASE_3_PLAN.md).

## Decision

The adhkar, their sources and their gradings come from Hisn al-Muslim by Said al-Qahtani. The text is copied by
`tool/build_hisn.py` from [Shamela](https://shamela.ws/book/31307) into `assets/adhkar/hisn.json`. Where it was found to differ from the 42nd edition,
the file follows the 42nd: six adhkar, kept in `EDITION_42` in the script and copied from the scanned pages. Two misprinted vowel
marks in 20 and one in 21 are corrected (Youssef, 2027-01-02). A checksum
test fails if it changes. A chapter shows in the app only when it is the same as the
Word file of the book on [IslamHouse](https://islamhouse.com/ar/books/2522/), which calls it the approved edition, or when Youssef has compared it with the
book. `tool/check_hisn.py` compares them and writes `reviewed.json`. Youssef changed this rule on 2026-12-31: comparing 132 chapters by eye was too much.

## Why

- The copyright page of the 42nd edition allows printing and distributing the book for free, without removing, adding or
  changing anything, with "وقف لله تعالى" on the cover. It speaks of printing: a free app and a public repo are our reading
  of it.
- Shamela has the footnotes, tied to each dhikr, and the page numbers of the print. The JSON files that were found have no usable
  footnotes, and one of them has a wrong count.

## Consequences

- The app names the book and its author, and shows "وقف لله تعالى".
- Shamela does not name its edition. The words were compared with the 42nd by a program that reads images, but not the vowel marks
  or the footnotes.
- The Word file does not name its edition either. It does not have the additions of the 42nd, so it is probably older. It is so close to
  Shamela that both probably come from one file: the comparison shows that our copy is the approved text, not that this text has no misprint.
- Seven chapters did not match, because of one dhikr each. Youssef opened five of them (11, 16, 28, 55, 111) on 2026-12-31, after the differences
  were shown to him and seen on the pages of the 42nd. They are in `BY_YOUSSEF` in the script. He opened 13 and 14 on 2027-01-02, with their
  misprints corrected as Dorar writes the words: [ADHKAR_REVIEW.md](../ADHKAR_REVIEW.md). This departs from the print, whose permission says to change nothing.
- The Word file is not in the repo. Only the numbers of the matching chapters are.
- Youssef chose the 42nd for these six because its number and date are known, it carries the permission, and it is the fuller one.
- `grading` in the file is worked out from the words of the footnote by the script. It is not a scholar's judgement. The exception is
  `dorar` (2027-01-02): 53 adhkar whose footnote only points to a book have the verdict of al-Albani, read on Dorar, which Youssef relies on.
