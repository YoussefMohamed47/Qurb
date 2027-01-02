import 'dart:convert';

import 'package:qurb/features/quran/domain/mushaf.dart';

/// Reads `pages.json` of `tool/build_mushaf.py`. Fails on a wrong shape: nothing is guessed.
Mushaf mushafFromFile(String text) {
  final json = jsonDecode(text) as Map<String, Object?>;
  final pages = (json['pages']! as List).cast<List<Object?>>();
  return Mushaf(
    surahs: [
      for (final (index, surah)
          in (json['surahs']! as List).cast<Map<String, Object?>>().indexed)
        Surah(
          number: index + 1,
          name: surah['name']! as String,
          ayatCount: surah['ayat']! as int,
          isMeccan: surah['meccan']! as bool,
          page: surah['page']! as int,
        ),
    ],
    juz: [
      for (final (index, juz)
          in (json['juz']! as List).cast<List<Object?>>().indexed)
        Juz(
          number: index + 1,
          start: (surah: juz[0]! as int, ayah: juz[1]! as int),
          page: juz[2]! as int,
        ),
    ],
    pages: [
      for (final (index, lines) in pages.indexed)
        MushafPage(index + 1, [
          for (final line in lines) _line(line! as Map<String, Object?>),
        ]),
    ],
  );
}

MushafLine _line(Map<String, Object?> line) => switch (line) {
  {'surah': final int surah} => SurahLine(surah),
  {'basmala': true} => const BasmalaLine(),
  {'center': final bool isCentered, 'ayat': final List<Object?> parts} =>
    AyatLine([
      for (final part in parts.cast<List<Object?>>())
        AyahPart((
          surah: part[0]! as int,
          ayah: part[1]! as int,
        ), (part[2]! as List).cast<String>()),
    ], isCentered: isCentered),
  _ => throw FormatException('Not a line of the Mushaf', line),
};
