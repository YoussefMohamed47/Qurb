# ADR-0004: Hisn al-Muslim is the source of the adhkar

**Accepted by Youssef on 2026-12-31**, with step 1 of the [Phase 3 plan](../PHASE_3_PLAN.md).

## Decision

The adhkar, their sources and their gradings come from Hisn al-Muslim by Said al-Qahtani. The text is copied by
`tool/build_hisn.py` from [Shamela](https://shamela.ws/book/31307) into `assets/adhkar/hisn.json`. Where it was found to differ from the 42nd edition,
the file follows the 42nd: six adhkar, kept in `EDITION_42` in the script and copied from the scanned pages as printed. A checksum
test fails if it changes. No chapter shows in the app before Youssef has compared it with the book.

## Why

- The copyright page of the 42nd edition allows printing and distributing the book for free, without removing, adding or
  changing anything, with "وقف لله تعالى" on the cover. It speaks of printing: a free app and a public repo are our reading
  of it.
- Shamela has the footnotes, tied to each dhikr, and the page numbers of the print. The JSON files that were found have no usable
  footnotes, and one of them has a wrong count.

## Consequences

- The app names the book and its author, and shows "وقف لله تعالى".
- Shamela does not name its edition. The words were compared with the 42nd, but not the vowel marks or the footnotes, so more differences
  can turn up in the review: [ADHKAR_REVIEW.md](../ADHKAR_REVIEW.md).
- Youssef chose the 42nd for these six because its number and date are known, it carries the permission, and it is the fuller one.
- `grading` in the file is worked out from the words of the footnote by the script. It is not a scholar's judgement.
