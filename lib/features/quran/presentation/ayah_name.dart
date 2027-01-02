import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';

extension AyahName on Mushaf {
  /// The surah and the ayah, or the ayat from [first] to [last].
  String nameOf(int surah, int first, [int? last]) {
    final name = this.surah(surah).name;
    return last == null || last == first
        ? '$name، آية ${arabicDigits(first)}'
        : '$name، الآيات ${arabicDigits(first)} إلى ${arabicDigits(last)}';
  }
}
