import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qurb/features/quran/domain/quran_search.dart';

void main() {
  // The real file, so no word of the Quran is typed here as its text.
  final ayat = [
    for (final line in File('assets/quran/quran-uthmani.txt').readAsLinesSync())
      if (line.split('|') case [final surah, final ayah, final text])
        Ayah((surah: int.parse(surah), ayah: int.parse(ayah)), text),
  ];
  final search = QuranSearch(ayat);

  // Each word is typed as people write today, with an ayah that has it in the older spelling.
  for (final (query, surah, ayah) in [
    ('الصلاة', 2, 3),
    ('الزكاة', 2, 43),
    ('العالمين', 1, 2),
    ('الرحمن', 1, 3),
    ('الليل', 2, 164),
    ('إبراهيم', 2, 124),
    ('النبيين', 2, 61),
    ('داود', 2, 251),
    ('يسألونك', 2, 189),
    ('مسؤولا', 17, 34),
    ('رؤوف', 2, 207),
    ('التوراة', 3, 3),
    ('إسرائيل', 2, 40),
    ('يا آدم', 2, 33),
    ('يا أيها', 2, 104),
    ('ويا قوم', 11, 52),
    ('ها أنتم', 3, 66),
    ('جاءوا', 12, 16),
    ('باءوا', 2, 61),
    ('لأذبحنه', 27, 21),
    ('اللذين', 41, 29),
    ('شيء', 18, 23),
    ('قالوا', 2, 11),
  ]) {
    test('"$query" finds $surah:$ayah', () {
      final found = search.find(query).map((match) => match.ayah.ref);
      expect(found, contains((surah: surah, ayah: ayah)));
    });
  }

  test('the first words of an ayah find it', () {
    for (var index = 0; index < ayat.length; index += 50) {
      final Ayah(:ref, :text) = ayat[index];
      final found = search.find(text.split(' ').take(3).join(' '));
      expect(found.map((match) => match.ayah.ref), contains(ref));
    }
  });

  test('a word with its marks finds the same as without them', () {
    List<Object> refs(String query) =>
        search.find(query).map((match) => match.ayah.ref).toList();
    expect(refs('الرَّحْمَٰنِ'), refs('الرحمن'));
  });

  test('the text of an ayah is never changed', () {
    expect(ayat, containsAll(search.find('الرحمن').map((m) => m.ayah)));
  });

  test('the words that were met are whole words', () {
    for (final (:ayah, :start, :end) in search.find('حمن')) {
      expect(start == 0 || ayah.text[start - 1] == ' ', isTrue);
      expect(end == ayah.text.length || ayah.text[end] == ' ', isTrue);
    }
  });

  for (final query in ['', ' ', 'ا', '؟!', 'abc', '(', '12']) {
    test('"$query" finds nothing', () {
      expect(search.find(query), isEmpty);
    });
  }
}
