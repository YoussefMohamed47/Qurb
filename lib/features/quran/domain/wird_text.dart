import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';

const _kahf = 18;

/// The text that goes with the picture of [page]. The words are the user's own: see "Group wird" in
/// docs/PRD.md.
String wirdText(Mushaf mushaf, MushafPage page, {required bool withKahf}) {
  final surahs = {for (final ayah in page.ayat) ayah.surah};
  final names = surahs.map((surah) => mushaf.surah(surah).name);
  return [
    'الورد اليومي :',
    'صفحة رقم ${arabicDigits(page.number)} من سورة ${names.first}',
    for (final name in names.skip(1)) 'وسورة $name',
    // Not twice, when the page itself is from it.
    if (withKahf && !surahs.contains(_kahf)) 'وسورة الكهف',
  ].join('\n');
}
