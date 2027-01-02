# Phase 4 plan: Quran and wird

**Status: step 1 is written (2027-01-02) and waits for Youssef on the phone. He then asked for
the tafsir before step 2, and the text that goes with a shared page. Both are written, and Youssef
confirmed them on the phone (2027-01-02), but not yet the download of the other five tafsirs. Step 2 is written, and confirmed by him
on the phone (2027-01-02).
Step 3 is next.** Youssef asked to start this phase while the phone
tests of the earlier phases are still open. Requirements: "Phase 4" and "Surah Al-Kahf on Friday" in [PRD.md](PRD.md).

## What the sources gave (read 2027-01-02)

| Finding | Source | Effect |
|---|---|---|
| The King Fahd Complex's site answers now. It refused on 2026-12-31. It has data files for developers, each with a SHA-256: Hafs 3.0, Warsh 3.0 and al-Muyassar 3.0 | [Developer platform](https://qurancomplex.gov.sa/quran-developer-platform) | The app's text can be compared with the official file, not a copy of it |
| That page says the files may be used in developing apps. No full terms were found on it | Same | Use in the app is fine. Putting them in the public repo is not settled |
| The Madinah Mushaf page by page: a layout of 604 pages with 15 lines (1421H print), and one font for each page, 136 MB as TTF, compressed | QUL: [layout](https://qul.tarteel.ai/resources/mushaf-layout/kfgqpc-v2-layout-1421h-print), [font](https://qul.tarteel.ai/resources/font/qpc-v2-font) | The page can look like the printed one, line by line |
| QUL lists the layout as CC BY 4.0, and the font under "KFGQPC Mushaf terms", which were not read. Downloads need a free account | Same | Youssef downloads them. The fonts stay out of git |
| 25 of the 604 pages begin at a different ayah in Tanzil's data and in Quranpedia's | Compared on 2027-01-02 | The start of each page must come from the layout that is drawn, never from another file |
| The Warsh text has 6,214 ayat and 604 pages, and each ayah has its number in Hafs. 78 ayat match more than one | [Quranpedia files](https://quranpedia.net/dumps) | Tafsir and bookmarks can be matched between the two |
| The six tafsirs are there by title, from 0.6 to 13 MB each, compressed. Free in apps. Republishing needs credit and the version | Same, [licence](https://quranpedia.net/dumps/LICENSE.md) | One source for all. Some titles appear twice, so the author and edition are checked first |
| All nine reciters are in MP3Quran, with the time of each ayah. Badr al-Turki is complete, Refaat has 31 surahs | [Reciters](https://www.mp3quran.net/api/v3/reciters?language=ar), [timings](https://www.mp3quran.net/api/v3/ayat_timing/reads) | One source for all. This answers the PRD's open point about Badr al-Turki |
| Of the nine, al-Husary and Abdul Basit have Warsh | Same | Warsh shows only these two |
| The API is free and needs no key. No terms for the recordings themselves were found | [Its guide](https://docs.mp3quran.net/llms.txt) | For personal use. To settle before any publishing, as with the adhan |
| Al-Baqarah by al-Husary is 191 MB in the best quality. Smaller ones exist, such as 64 kbps | [Audio guide](https://docs.mp3quran.net/play-audio.md) | Play from the internet, and download only what the user asks for |

## How

- **The page (Hafs):** drawn in Flutter from the layout and the fonts of the pages. Only the fonts near the open page are loaded. Crisp at any size, works in dark mode,
  and a tap finds the ayah. If one page fails to load, the app says so and never shows the page with a wrong font.
- **The Tanzil file stays** for the search, the widgets and the adhkar (ADR-0002). A tool run by hand checks that both give the same Quran,
  ayah by ayah.
- **Search:** in a separate copy of the text without marks, made in memory. The results show the original text.
- **Where he stopped, the khatmah, bookmarks and the wird** are saved in native storage, because the Now Bar needs them without Flutter. Each
  place is saved as surah, ayah and riwayah, and not as a page number only.
- **The wird:** 4 pages after each prayer, 20 a day, so 604 pages take about 30 days. The number can be changed. What was missed stays
  as the next portion: nothing is skipped, and the end date moves.
- **Now Bar:** a button "الورد" on the notification, as with the adhkar. The pill, the countdown and the refresh do not change. If it makes the Now Bar
  less stable, it is removed.
- **Tafsir:** a sheet over the page for the chosen ayah. When one entry covers several ayat, it names them. Al-Muyassar comes with the app, and
  the others are downloaded when chosen, and checked with their SHA-256.
- **Recitation:** a native player with a media notification. It marks the ayah being recited, from the timings. **The system's media card shares the Now Bar,
  so the prayer may be covered while it plays.** The PRD already accepts this for music.
- **Group wird:** the page is drawn to a picture and given to the share sheet, with the texts of the PRD. Sending stays manual.
- **Internet:** the app gets the `INTERNET` permission, which a release build does not have today. It is used only for recitations and tafsir. No location is ever sent.
- **New package:** only AndroidX Media3, Google's player, for the recitation: background playback, the media controls and audio focus.
  Everything else uses what is there.

## Work, in order

Each step ends with a **stop** for Youssef.

1. **The Mushaf.** The files, their checksums and the check against the official text. Then the page, turning pages, the list of surahs and juz, going to a page,
   and opening where he stopped. The bottom bar gets "القرآن".
2. **Search and bookmarks** in colours, with a tap on an ayah to choose it.
3. **The wird and the khatmah:** the portion after each prayer, the progress, the Now Bar button, and the Friday reminder of Surah Al-Kahf.
4. **Tafsir:** of one ayah, or of the whole page (Youssef, 2027-01-02). Al-Muyassar first, then the five that are downloaded.
5. **Group wird:** the picture, the texts, and the morning and night reminders.
6. **Recitation:** play, mark the ayah, download, and the list of reciters.
7. **Warsh:** its text, its pages and its two reciters. Last, because it touches every step before it. Whether its page can be drawn line by line like
   Hafs is not known yet.

The khatmah of Ramadan mode uses step 3, and comes with Phase 5.

## Step 2: what was done (2027-01-02)

- **Search** looks in a copy of the Tanzil text that has only its letters, made in memory. Kotlin reads the file, as it does for the widget. What is shown is always the
  text of the file, with the words that were met in another colour.
- **Today's spelling finds the older one** of the Mushaf: الصلاة, إبراهيم, الليل, يسألونك, "يا أيها". It looks for the letters anywhere in a word, so a short word such as "قل" finds
  many others too. The results are in the order of the Mushaf.
- **12:11, 17:7 and 52:37** are found, but their text is not shown in the results, as in the widget. A tap opens the page.
- **Bookmarks:** four colours, one for an ayah, chosen in the sheet that a long press opens. The colour is behind the number of the ayah. The list is the third tab of the Quran page.
  They are saved in native storage as surah, ayah and riwayah.
- **The place where he stopped** stays when an ayah is opened from the search or from a bookmark, until he turns the page there.
- **A shared picture** leaves out the bookmarks and the colour of a found ayah.

## Step 4: what was done (2027-01-02)

- **Al-Muyassar** comes from the Complex's own file, version 3.0, with the SHA-256 on its site. All 6,236 ayat are there, in order. `tool/build_tafsir.py` writes it into
  `assets/tafsir/`, outside git, and changes no character. 28:33 and 28:34 have one text. A few number marks such as "99]" are broken in the source and stay as they are.
- **Choosing an ayah** came forward from step 2: a long press gives it another colour and opens its tafsir. A button opens the tafsir of the whole page.
- **The words of the Quran** quoted in the tafsir are drawn in the Hafs font that comes with the file.
- **The other five** are downloaded from Quranpedia when Youssef chooses one in the sheet (his choice, 2027-01-02). The SHA-256 comes from the site's own list at that moment,
  because the site rebuilds its files. This finds a broken download, and not a change made on the site itself. Then the book number and all 6,236 ayat are checked. Until all is
  right a marker file is in the book's folder, and the book is not used.
- **Their text** is in pages of the printed book, so it can begin with the end of the ayah before. The sheet says so, and shows the volume and the page. The HTML is read into
  text, Quran words, headings, poems and footnotes. All five books were compared before and after: every letter is there and in order.
- **On the phone** a book is one file for each surah, from about 7 MB (السعدي) to 38 MB (الطبري). There is no button to delete one yet. A book that cannot be
  read any more can be downloaded again, and what an interrupted download left is deleted the next time.
- **Copy and share as text** (Youssef, 2027-01-02): the title, the tafsir with its footnotes, and the source. A text of more than 100,000 characters is refused with a message,
  because Android and other apps do not take it. In the large books this can happen with a whole page, and with a few single ayat.
- **New package:** `crypto`, from the Dart team, for the SHA-256. It was already there through other packages.

| Tafsir | File | Edition | Covers | Used |
|---|---|---|---|---|
| السعدي | `tafsir-book-3` | Al-Risalah 1420, al-Luwayhiq | 6,236 ayat | Yes |
| الطبري | `tafsir-book-4` | Al-Risalah 1420, Ahmad Shakir | 6,236 | Yes |
| القرطبي | `tafsir-book-366` | Dar al-Kutub al-Misriyyah 1384, al-Barduni | 6,236 | Yes |
| ابن كثير | `tafsir-book-136` | Dar Taybah 1420, Sami Salamah | 6,057 | No: 179 ayat are missing, and texts of several sources are mixed |
| ابن كثير | `tafsir-book-331` | Dar al-Kutub al-Ilmiyyah 1419 | 6,236 | Yes |
| البغوي | `tafsir-book-2` | Dar Taybah 1417, al-Nimr | 6,236 | Yes: the quotes from the Quran are marked |
| البغوي | `tafsir-book-261` | Dar Ihya al-Turath 1420, al-Mahdi | 6,236 | No: fewer marks, and many notes of the editor |

## Tests

- Every Quran file matches its checksum. All 604 pages exist, and together they have each of the 6,236 ayat once and in order.
- The page's text equals the official text. Search never changes the shown text, and finds a word with and without marks.
- The portion after a prayer, a missed portion, the end of a khatmah and the start of the next one.
- The reading place survives a restart, and Surah Al-Kahf does not move it.
- The wird button never hides the adhkar button, and the countdown stays the same with both.
- A tafsir entry for several ayat is found from each of them. A broken download is refused.
- The group text with one surah, with two, and on Friday morning.
- A reciter shows only the surahs that exist, and only in the chosen riwayah.
- A Warsh ayah leads to the right Hafs number, also where it matches more than one.

## Risks

- **Size:** the fonts add about 136 MB to the app, and 208 MB unpacked (measured; the plan first said 100 MB). It is not going to a store, and the alternative is a page that does not match the print.
- **Three ayat** (12:11, 17:7, 52:37) have one sign that differs between Tanzil and the copy of the Complex's text. The official file is compared in step 1.
- **The Now Bar** gets another button before its full-day test was done. That test should come before step 3.

## Decisions for Youssef

1. **The page:** exactly like the printed Madinah Mushaf, with about 136 MB more? Recommended: yes. The other way is flowing text, which is small but has other line breaks.
2. **The wird button and the adhkar button** come at the same time. Recommended: both show after the prayer, adhkar first.
3. **The group reminders:** the PRD says that the user decides. Recommended: he sets both times himself, each has a switch, and they are off at first.
   The text is a field with a hint, and checkboxes add the page, the tafsir and the line about Al-Kahf.
4. **The Al-Kahf reminder:** when? Recommended: Friday morning at 9:00, and he can change it.
5. **Recitations from MP3Quran** for personal use, although no terms for the recordings were found? Recommended: yes, and settle it before any publishing.

## Step 1: what was done (2027-01-02)

- **The four files** are checked by their SHA-256. `tool/build_mushaf.py` writes them into `assets/mushaf/`, which git ignores, and stops when the pages do not agree with the
  official text: every ayah once, in order, on its official page, with its number of words, and every sign in the font of its page.
- **Two ayat have another number of words than the official text:** in 15:7 a word is two signs, and in 37:130 two words are one sign. This explains the shift from page 263 to 451.
- **Every page begins with a new ayah,** so the place where the user stopped is saved as the first ayah of the page.
- **The basmala above a surah** has no sign of its own in the files. It is drawn with the words of 1:1, from the font of page 1.
- **Against Tanzil,** without pause marks, 6,232 of 6,236 ayat are the same. In 35:43 and 11:41 a sign is written with another character. 12:11 and 17:7
  have a different sign, and 52:37 is now the same as the official text. The widget still leaves out all three until Youssef decides.
- **The page fills the screen** (Youssef's choice, 2027-01-02): no frame and no title bar, the juz and the surah above and the number below. It is dark at first, and a
  button makes it light. The rest of the app has no dark mode. A tap shows the status bar and the buttons, so choosing an ayah in step 2 is a long press.
- **Sharing the page** as a picture came forward from step 5 (Youssef, 2027-01-02): a button next to the light and dark one. It shares the page as shown, and sending stays
  manual.
- **The text with the picture** came forward from step 5 too (Youssef, 2027-01-02): the share button offers the picture alone, or with the text of the wird. The rule of the
  line about Al-Kahf is in the PRD. The reminders of the group wird still come in step 5.
- **Known limit:** Flutter keeps a loaded font until the app closes, so a long session that opens many pages uses more
  memory: about 0.35 MB for each page.
- **Not verified on the phone.** The checks are in [DEVICE_TEST_LOG.md](DEVICE_TEST_LOG.md).
