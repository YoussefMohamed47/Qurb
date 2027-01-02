import 'dart:convert';

import 'package:qurb/features/quran/domain/tafsir.dart';

/// Reads `muyassar.json` of `tool/build_tafsir.py`. Fails on a wrong shape: nothing is guessed.
List<TafsirSurah> muyassarFromFile(String json) {
  final entries =
      ((jsonDecode(json) as Map<String, Object?>)['entries']! as List)
          .cast<List<Object?>>();
  final surahs = <TafsirSurah>[];
  for (final [surah as int, first as int, last as int, parts as List]
      in entries) {
    if (surah > surahs.length) {
      surahs.add(TafsirSurah(number: surah, texts: [], ayat: []));
    }
    final TafsirSurah(:texts, :ayat) = surahs.last;
    for (var ayah = first; ayah <= last; ayah++) {
      ayat.add([texts.length]);
    }
    texts.add(
      TafsirText(
        entry: (first: first, last: last),
        body: [
          // Every second part is a quote from the Quran.
          for (final (index, part) in parts.cast<String>().indexed)
            if (part.isNotEmpty)
              (
                text: part,
                style: index.isOdd ? TafsirStyle.quranFont : TafsirStyle.plain,
              ),
        ],
      ),
    );
  }
  return surahs;
}

/// One surah of a downloaded book, as the app keeps it on the phone.
String surahToFile(TafsirSurah surah) => jsonEncode({
  'texts': [
    for (final text in surah.texts)
      [
        _partsToJson(text.body),
        _partsToJson(text.notes),
        text.volume,
        text.page,
      ],
  ],
  'ayat': surah.ayat,
});

TafsirSurah surahFromFile(int number, String text) {
  final json = jsonDecode(text) as Map<String, Object?>;
  return TafsirSurah(
    number: number,
    texts: [
      for (final text in (json['texts']! as List).cast<List<Object?>>())
        TafsirText(
          body: _partsFromJson(text[0]!),
          notes: _partsFromJson(text[1]!),
          volume: text[2] as int?,
          page: text[3] as int?,
        ),
    ],
    ayat: [for (final places in json['ayat']! as List) (places as List).cast()],
  );
}

List<Object> _partsToJson(List<TafsirPart> parts) => [
  for (final part in parts) [part.style.index, part.text],
];

List<TafsirPart> _partsFromJson(Object parts) => [
  for (final part in (parts as List).cast<List<Object?>>())
    (text: part[1]! as String, style: TafsirStyle.values[part[0]! as int]),
];
