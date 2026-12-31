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
- `joined_ayat.txt`: not from Tanzil. The numbers of the ayat that are read with the next one, from the pause marks of the IndoPak text on
  quran.com. Made by `tool/build_joined_ayat.py`. It has no Quran text.

## Compared with the Madinah Mushaf

Tanzil describes the text as "as in Madina Mushaf", but does not name the riwayah. On 2026-12-31 Youssef asked to check it against a trusted
source instead of comparing a printed copy by eye. `tool/check_quran.py` compares all 6,236 ayat with the King Fahd Complex data (Hafs, version 18).

- **The letters and vowel marks are the same in 6,233 ayat.** Some signs are written with other characters, such as the seat of a hamza;
  the script lists them. In 12:11, 17:7 and 52:37 one sign is different. It is not known which is right, so the widget does not show them.
  Look at them in a printed Mushaf before Phase 4.
- Pause marks differ in 326 ayat. Editions of the Mushaf differ in them.
- The Complex's site refused the connection, so the data came from [a copy on GitHub](https://github.com/ibnhazm/KFGQPC). quran.com serves
  exactly the same text. Both are copies of one source, and neither is the Complex's own site.
- The Mushaf draws tanween in two shapes, for the rules of recitation. Tanzil has one shape, so the app shows one. The reading is the same.
