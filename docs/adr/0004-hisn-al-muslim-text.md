# ADR-0004: Hisn al-Muslim is the source of the adhkar

**Accepted by Youssef on 2026-12-31**, with step 1 of the [Phase 3 plan](../PHASE_3_PLAN.md).

## Decision

The adhkar, their sources and their gradings come from Hisn al-Muslim by Said al-Qahtani. The text is copied by
`tool/build_hisn.py` from [Shamela](https://shamela.ws/book/31307) into `assets/adhkar/hisn.json`, whole and unchanged. A checksum
test fails if it changes. No chapter shows in the app before Youssef has compared it with the book.

## Why

- The copyright page of the 42nd edition allows printing and distributing the book for free, without removing, adding or
  changing anything, with "وقف لله تعالى" on the cover. It speaks of printing: a free app and a public repo are our reading
  of it.
- Shamela has the footnotes, tied to each dhikr, and the page numbers of the print. The JSON files that were found have no usable
  footnotes, and one of them has a wrong count.

## Consequences

- The app names the book and its author, and shows "وقف لله تعالى".
- Shamela does not name its edition. Its text differs from the 42nd in at least six adhkar, listed in
  [ADHKAR_REVIEW.md](../ADHKAR_REVIEW.md). Which text to follow there is still open.
- `grading` in the file is worked out from the words of the footnote by the script. It is not a scholar's judgement.
