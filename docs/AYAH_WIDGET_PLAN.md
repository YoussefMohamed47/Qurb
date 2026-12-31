# Phase 2, step 5: the ayah widget

**Status: approved by Youssef on 2026-12-31 and written the same day. Not seen on a phone. The list is not reviewed yet,
so the widget shows a message and no ayah. After the review, set `IS_AYAH_LIST_REVIEWED` in `quran/AyahList.kt` to true.** Requirements: "Phase 2" in [PRD.md](PRD.md).

## What it does

- One new widget, "آية". It is placed at 4x2 and can be made as small as 2x2.
- It shows one whole ayah, with the surah name and ayah number under it. These two cannot be hidden: the source is always shown.
- The ayah changes about every 5 minutes (Youssef's choice, 2026-12-31), in a mixed order that goes through the whole list
  before it repeats. While the phone sleeps it does not change; it catches up when the phone wakes, so some ayat are skipped.
- Any size from 2x2 up (asked by Youssef on 2026-12-31). The text grows with the widget, up to twice its size.
- Narrower than 4 columns it picks only from the short ayat. An ayah is never cut: the text shrinks until it fits.
- The four styles, text size, text colour, background, transparency and corners work as in the other widgets.
- A tap shows the next ayah, on that widget only (asked by Youssef on 2026-12-31). The timer keeps running. So a tap
  does not open the app, as it does on the other widgets.

## How

- **Text:** the two Tanzil files are packed with the app, and Kotlin reads them without Flutter, as it does the fonts.
  The code holds only references such as `2:152`. The text is shown as it is in the file, with its pause marks and signs.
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

1. `quran/`: read an ayah and a surah name, the list of references, and the choice by time.
2. `widget/`: the new kind, its provider, layout and drawing, and the case without a place.
3. Flutter: the new kind in the widget settings, without the font and "what shows" options, and the Tanzil credit.
4. Docs: Feature Map, glossary, design, test log. Then **stop** for the phone test.

## Tests

- Every reference exists in the file, and none is the first ayah of a surah: Tanzil puts the basmala before those.
- The text that is read equals the line in the file, character by character.
- The same 5 minutes give the same ayah, the next 5 give another, and a full round has every ayah once.
- The text grows with the widget and stops at twice its size.
- Saved widget settings are still read correctly. The settings page hides the font option for this kind.

## Needed from Youssef

1. **Review the list below**, and compare each ayah with a printed Madinah Mushaf (Hafs) in the same pass. That comparison is
   required by [ADR-0002](adr/0002-tanzil-quran-text.md) before any ayah is shown.
2. **The phone test**, in [DEVICE_TEST_LOG.md](DEVICE_TEST_LOG.md), after the review.

## The proposed list

42 ayat. The choice of references is a suggestion, not a scholar's selection. The text and surah names were copied by a script from
the Tanzil files in `assets/quran/` (Tanzil Project, [tanzil.net](https://tanzil.net), CC BY 3.0). Do not edit them here.
"Page" is the page in the 604-page Madinah Mushaf, from the same files.

### Short, for both sizes (16)

| Ref | Page | Surah | Ayah | OK |
|---|---|---|---|---|
| 2:152 | 23 | البقرة | فَٱذْكُرُونِىٓ أَذْكُرْكُمْ وَٱشْكُرُوا۟ لِى وَلَا تَكْفُرُونِ |  |
| 7:199 | 176 | الأعراف | خُذِ ٱلْعَفْوَ وَأْمُرْ بِٱلْعُرْفِ وَأَعْرِضْ عَنِ ٱلْجَـٰهِلِينَ |  |
| 11:115 | 234 | هود | وَٱصْبِرْ فَإِنَّ ٱللَّهَ لَا يُضِيعُ أَجْرَ ٱلْمُحْسِنِينَ |  |
| 14:41 | 260 | ابراهيم | رَبَّنَا ٱغْفِرْ لِى وَلِوَٰلِدَىَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ ٱلْحِسَابُ |  |
| 16:128 | 281 | النحل | إِنَّ ٱللَّهَ مَعَ ٱلَّذِينَ ٱتَّقَوا۟ وَّٱلَّذِينَ هُم مُّحْسِنُونَ |  |
| 21:107 | 331 | الأنبياء | وَمَآ أَرْسَلْنَـٰكَ إِلَّا رَحْمَةً لِّلْعَـٰلَمِينَ |  |
| 23:118 | 349 | المؤمنون | وَقُل رَّبِّ ٱغْفِرْ وَٱرْحَمْ وَأَنتَ خَيْرُ ٱلرَّٰحِمِينَ |  |
| 33:3 | 418 | الأحزاب | وَتَوَكَّلْ عَلَى ٱللَّهِ ۚ وَكَفَىٰ بِٱللَّهِ وَكِيلًا |  |
| 33:41 | 423 | الأحزاب | يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوا۟ ٱذْكُرُوا۟ ٱللَّهَ ذِكْرًا كَثِيرًا |  |
| 51:56 | 523 | الذاريات | وَمَا خَلَقْتُ ٱلْجِنَّ وَٱلْإِنسَ إِلَّا لِيَعْبُدُونِ |  |
| 55:60 | 533 | الرحمن | هَلْ جَزَآءُ ٱلْإِحْسَـٰنِ إِلَّا ٱلْإِحْسَـٰنُ |  |
| 73:8 | 574 | المزمل | وَٱذْكُرِ ٱسْمَ رَبِّكَ وَتَبَتَّلْ إِلَيْهِ تَبْتِيلًا |  |
| 87:14 | 591 | الأعلى | قَدْ أَفْلَحَ مَن تَزَكَّىٰ |  |
| 93:5 | 596 | الضحى | وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰٓ |  |
| 94:6 | 596 | الشرح | إِنَّ مَعَ ٱلْعُسْرِ يُسْرًا |  |
| 99:7 | 599 | الزلزلة | فَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ خَيْرًا يَرَهُۥ |  |

### Longer, for 4x2 only (26)

| Ref | Page | Surah | Ayah | OK |
|---|---|---|---|---|
| 2:153 | 23 | البقرة | يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوا۟ ٱسْتَعِينُوا۟ بِٱلصَّبْرِ وَٱلصَّلَوٰةِ ۚ إِنَّ ٱللَّهَ مَعَ ٱلصَّـٰبِرِينَ |  |
| 3:8 | 50 | آل عمران | رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً ۚ إِنَّكَ أَنتَ ٱلْوَهَّابُ |  |
| 3:139 | 67 | آل عمران | وَلَا تَهِنُوا۟ وَلَا تَحْزَنُوا۟ وَأَنتُمُ ٱلْأَعْلَوْنَ إِن كُنتُم مُّؤْمِنِينَ |  |
| 3:200 | 76 | آل عمران | يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوا۟ ٱصْبِرُوا۟ وَصَابِرُوا۟ وَرَابِطُوا۟ وَٱتَّقُوا۟ ٱللَّهَ لَعَلَّكُمْ تُفْلِحُونَ |  |
| 6:162 | 150 | الأنعام | قُلْ إِنَّ صَلَاتِى وَنُسُكِى وَمَحْيَاىَ وَمَمَاتِى لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ |  |
| 7:56 | 157 | الأعراف | وَلَا تُفْسِدُوا۟ فِى ٱلْأَرْضِ بَعْدَ إِصْلَـٰحِهَا وَٱدْعُوهُ خَوْفًا وَطَمَعًا ۚ إِنَّ رَحْمَتَ ٱللَّهِ قَرِيبٌ مِّنَ ٱلْمُحْسِنِينَ |  |
| 9:51 | 195 | التوبة | قُل لَّن يُصِيبَنَآ إِلَّا مَا كَتَبَ ٱللَّهُ لَنَا هُوَ مَوْلَىٰنَا ۚ وَعَلَى ٱللَّهِ فَلْيَتَوَكَّلِ ٱلْمُؤْمِنُونَ |  |
| 13:28 | 252 | الرعد | ٱلَّذِينَ ءَامَنُوا۟ وَتَطْمَئِنُّ قُلُوبُهُم بِذِكْرِ ٱللَّهِ ۗ أَلَا بِذِكْرِ ٱللَّهِ تَطْمَئِنُّ ٱلْقُلُوبُ |  |
| 14:7 | 256 | ابراهيم | وَإِذْ تَأَذَّنَ رَبُّكُمْ لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ ۖ وَلَئِن كَفَرْتُمْ إِنَّ عَذَابِى لَشَدِيدٌ |  |
| 14:40 | 260 | ابراهيم | رَبِّ ٱجْعَلْنِى مُقِيمَ ٱلصَّلَوٰةِ وَمِن ذُرِّيَّتِى ۚ رَبَّنَا وَتَقَبَّلْ دُعَآءِ |  |
| 16:18 | 269 | النحل | وَإِن تَعُدُّوا۟ نِعْمَةَ ٱللَّهِ لَا تُحْصُوهَآ ۗ إِنَّ ٱللَّهَ لَغَفُورٌ رَّحِيمٌ |  |
| 17:80 | 290 | الإسراء | وَقُل رَّبِّ أَدْخِلْنِى مُدْخَلَ صِدْقٍ وَأَخْرِجْنِى مُخْرَجَ صِدْقٍ وَٱجْعَل لِّى مِن لَّدُنكَ سُلْطَـٰنًا نَّصِيرًا |  |
| 18:46 | 299 | الكهف | ٱلْمَالُ وَٱلْبَنُونَ زِينَةُ ٱلْحَيَوٰةِ ٱلدُّنْيَا ۖ وَٱلْبَـٰقِيَـٰتُ ٱلصَّـٰلِحَـٰتُ خَيْرٌ عِندَ رَبِّكَ ثَوَابًا وَخَيْرٌ أَمَلًا |  |
| 20:14 | 313 | طه | إِنَّنِىٓ أَنَا ٱللَّهُ لَآ إِلَـٰهَ إِلَّآ أَنَا۠ فَٱعْبُدْنِى وَأَقِمِ ٱلصَّلَوٰةَ لِذِكْرِىٓ |  |
| 20:132 | 321 | طه | وَأْمُرْ أَهْلَكَ بِٱلصَّلَوٰةِ وَٱصْطَبِرْ عَلَيْهَا ۖ لَا نَسْـَٔلُكَ رِزْقًا ۖ نَّحْنُ نَرْزُقُكَ ۗ وَٱلْعَـٰقِبَةُ لِلتَّقْوَىٰ |  |
| 25:58 | 365 | الفرقان | وَتَوَكَّلْ عَلَى ٱلْحَىِّ ٱلَّذِى لَا يَمُوتُ وَسَبِّحْ بِحَمْدِهِۦ ۚ وَكَفَىٰ بِهِۦ بِذُنُوبِ عِبَادِهِۦ خَبِيرًا |  |
| 29:69 | 404 | العنكبوت | وَٱلَّذِينَ جَـٰهَدُوا۟ فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا ۚ وَإِنَّ ٱللَّهَ لَمَعَ ٱلْمُحْسِنِينَ |  |
| 33:56 | 426 | الأحزاب | إِنَّ ٱللَّهَ وَمَلَـٰٓئِكَتَهُۥ يُصَلُّونَ عَلَى ٱلنَّبِىِّ ۚ يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوا۟ صَلُّوا۟ عَلَيْهِ وَسَلِّمُوا۟ تَسْلِيمًا |  |
| 40:60 | 474 | غافر | وَقَالَ رَبُّكُمُ ٱدْعُونِىٓ أَسْتَجِبْ لَكُمْ ۚ إِنَّ ٱلَّذِينَ يَسْتَكْبِرُونَ عَنْ عِبَادَتِى سَيَدْخُلُونَ جَهَنَّمَ دَاخِرِينَ |  |
| 42:19 | 485 | الشورى | ٱللَّهُ لَطِيفٌۢ بِعِبَادِهِۦ يَرْزُقُ مَن يَشَآءُ ۖ وَهُوَ ٱلْقَوِىُّ ٱلْعَزِيزُ |  |
| 47:7 | 507 | محمد | يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓا۟ إِن تَنصُرُوا۟ ٱللَّهَ يَنصُرْكُمْ وَيُثَبِّتْ أَقْدَامَكُمْ |  |
| 49:10 | 516 | الحجرات | إِنَّمَا ٱلْمُؤْمِنُونَ إِخْوَةٌ فَأَصْلِحُوا۟ بَيْنَ أَخَوَيْكُمْ ۚ وَٱتَّقُوا۟ ٱللَّهَ لَعَلَّكُمْ تُرْحَمُونَ |  |
| 50:16 | 519 | ق | وَلَقَدْ خَلَقْنَا ٱلْإِنسَـٰنَ وَنَعْلَمُ مَا تُوَسْوِسُ بِهِۦ نَفْسُهُۥ ۖ وَنَحْنُ أَقْرَبُ إِلَيْهِ مِنْ حَبْلِ ٱلْوَرِيدِ |  |
| 59:18 | 548 | الحشر | يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوا۟ ٱتَّقُوا۟ ٱللَّهَ وَلْتَنظُرْ نَفْسٌ مَّا قَدَّمَتْ لِغَدٍ ۖ وَٱتَّقُوا۟ ٱللَّهَ ۚ إِنَّ ٱللَّهَ خَبِيرٌۢ بِمَا تَعْمَلُونَ |  |
| 64:11 | 557 | التغابن | مَآ أَصَابَ مِن مُّصِيبَةٍ إِلَّا بِإِذْنِ ٱللَّهِ ۗ وَمَن يُؤْمِنۢ بِٱللَّهِ يَهْدِ قَلْبَهُۥ ۚ وَٱللَّهُ بِكُلِّ شَىْءٍ عَلِيمٌ |  |
| 67:13 | 563 | الملك | وَأَسِرُّوا۟ قَوْلَكُمْ أَوِ ٱجْهَرُوا۟ بِهِۦٓ ۖ إِنَّهُۥ عَلِيمٌۢ بِذَاتِ ٱلصُّدُورِ |  |

### Not in the list unless Youssef adds them

| Ref | Page | Surah | Ayah | Why it needs a decision |
|---|---|---|---|---|
| 15:49 | 264 | الحجر | ۞ نَبِّئْ عِبَادِىٓ أَنِّىٓ أَنَا ٱلْغَفُورُ ٱلرَّحِيمُ | The next ayah (15:50) completes it with the warning |
| 25:74 | 366 | الفرقان | وَٱلَّذِينَ يَقُولُونَ رَبَّنَا هَبْ لَنَا مِنْ أَزْوَٰجِنَا وَذُرِّيَّـٰتِنَا قُرَّةَ أَعْيُنٍ وَٱجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا | The sentence is completed in 25:75 |
| 16:97 | 278 | النحل | مَنْ عَمِلَ صَـٰلِحًا مِّن ذَكَرٍ أَوْ أُنثَىٰ وَهُوَ مُؤْمِنٌ فَلَنُحْيِيَنَّهُۥ حَيَوٰةً طَيِّبَةً ۖ وَلَنَجْزِيَنَّهُمْ أَجْرَهُم بِأَحْسَنِ مَا كَانُوا۟ يَعْمَلُونَ | Long: small text in the 4x2 size |
| 39:53 | 464 | الزمر | ۞ قُلْ يَـٰعِبَادِىَ ٱلَّذِينَ أَسْرَفُوا۟ عَلَىٰٓ أَنفُسِهِمْ لَا تَقْنَطُوا۟ مِن رَّحْمَةِ ٱللَّهِ ۚ إِنَّ ٱللَّهَ يَغْفِرُ ٱلذُّنُوبَ جَمِيعًا ۚ إِنَّهُۥ هُوَ ٱلْغَفُورُ ٱلرَّحِيمُ | Long: small text in the 4x2 size |
