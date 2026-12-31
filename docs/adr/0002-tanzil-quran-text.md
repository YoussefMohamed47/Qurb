# ADR-0002: Tanzil is the source of the Quran text

**Accepted by Youssef on 2026-12-31.**

## Decision

The Quran text comes from the [Tanzil](https://tanzil.net/download/) Uthmani text. The file goes into the repo
exactly as downloaded, with its copyright notice, a checksum, and a test that fails if it changes. The app names
Tanzil as the source and links to tanzil.net.

## Why

- [Its terms](https://tanzil.net/docs/text_license) allow verbatim copies and use in any app, so the file can be
  in a public repo. Changing the text is not allowed.
- King Fahd Complex is the official publisher, but its site refused the connection on 2026-12-31, so its terms
  could not be read.
- QuranEnc's terms are written for translations and do not clearly cover its Quran text.

## The files

Downloaded on 2026-12-31 to `assets/quran/`. `QuranFilesTest.kt` holds their checksums.

- `quran-uthmani.txt`: Uthmani, version 1.1, text with aya numbers, with pause marks, sajdah signs, rub-el-hizb
  signs and tatweel. Its copyright notice is at its end.
- `quran-data.xml`: surah names and ayah counts, version 1.0, also CC BY.
- In the text file, the first ayah of a surah also carries the basmala before it.

## Still to check

Tanzil describes the text as "as in Madina Mushaf", but does not name the riwayah. Compare a sample with a printed Madinah Mushaf (Hafs)
before any ayah is shown.
