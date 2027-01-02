import 'package:flutter_test/flutter_test.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/wird_text.dart';

MushafPage _page(List<int> surahs) => MushafPage(42, [
  for (final surah in surahs)
    AyatLine([
      AyahPart((surah: surah, ayah: 1), const ['x']),
    ], isCentered: false),
]);

void main() {
  final mushaf = Mushaf(
    surahs: [
      for (final (index, name) in ['أ', 'ب', 'ج'].indexed)
        Surah(
          number: index + 1,
          name: name,
          ayatCount: 1,
          isMeccan: true,
          page: 1,
        ),
    ],
    juz: const [],
    pages: const [],
  );

  test('the text has the page and its surah', () {
    expect(
      wirdText(mushaf, _page([2]), withKahf: false),
      'الورد اليومي :\nصفحة رقم ٤٢ من سورة ب',
    );
  });

  test('every other surah of the page has its own line', () {
    expect(
      wirdText(mushaf, _page([1, 2, 3]), withKahf: false),
      'الورد اليومي :\nصفحة رقم ٤٢ من سورة أ\nوسورة ب\nوسورة ج',
    );
  });

  test('a page of Al-Kahf does not name it twice', () {
    final withKahf = Mushaf(
      surahs: [
        for (var number = 1; number <= 18; number++)
          Surah(
            number: number,
            name: '$number',
            ayatCount: 1,
            isMeccan: true,
            page: 1,
          ),
      ],
      juz: const [],
      pages: const [],
    );
    expect(
      wirdText(withKahf, _page([18]), withKahf: true),
      'الورد اليومي :\nصفحة رقم ٤٢ من سورة 18',
    );
  });

  test('on Friday morning Al-Kahf is the last line', () {
    expect(
      wirdText(mushaf, _page([2]), withKahf: true),
      'الورد اليومي :\nصفحة رقم ٤٢ من سورة ب\nوسورة الكهف',
    );
  });
}
