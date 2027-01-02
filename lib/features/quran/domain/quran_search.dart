import 'package:qurb/features/quran/domain/mushaf.dart';

/// One ayah as the Tanzil file has it. [text] is never changed.
class Ayah {
  const Ayah(this.ref, this.text, {this.isSettled = true});

  final AyahRef ref;
  final String text;

  /// False for an ayah with a sign that differs from the Madinah Mushaf. It is found, and its text is not shown.
  final bool isSettled;
}

/// An ayah that was found, and the whole words of its text from [start] to [end] that the search met.
typedef AyahMatch = ({Ayah ayah, int start, int end});

/// Finds words in a second copy of the text, which has only the letters. The Quran has an older spelling, so a
/// letter of today's spelling also finds its older form: "الصلاة" finds the word that is written with a waw.
class QuranSearch {
  QuranSearch(List<Ayah> ayat) : _ayat = ayat.map(_Plain.new).toList();

  /// One letter would find nearly every ayah.
  static const minLetters = 2;

  final List<_Plain> _ayat;

  static bool isLongEnough(String query) =>
      _typed.allMatches(query).length >= minLetters;

  /// The ayat with [query], in their order. Nothing when it has less than [minLetters] letters.
  List<AyahMatch> find(String query) {
    if (!isLongEnough(query)) return const [];
    final pattern = _patternOf(query);
    final found = <AyahMatch>[];
    for (final plain in _ayat) {
      final match = pattern.firstMatch(plain.letters);
      if (match == null) continue;
      final text = plain.ayah.text;
      final start = plain.places[match.start];
      final end = plain.places[match.end - 1];
      final before = text.lastIndexOf(' ', start) + 1;
      final after = text.indexOf(' ', end);
      found.add((
        ayah: plain.ayah,
        start: before,
        end: after < 0 ? text.length : after,
      ));
    }
    return found;
  }
}

/// The letters of an ayah, and the place of each one in its text.
class _Plain {
  _Plain(this.ayah) {
    final buffer = StringBuffer();
    final text = ayah.text;
    var isOnTatweel = false;
    for (var index = 0; index < text.length; index++) {
      final sign = text[index];
      if (sign == _tatweel) isOnTatweel = true;
      final isSilent = sign == 'ا' && text.startsWith(_silentSign, index + 1);
      final letter = isSilent
          ? _silentSign
          : sign == _hamzaAbove && isOnTatweel
          ? 'ء'
          : _letters[sign];
      if (letter == null) continue;
      isOnTatweel = false;
      // A pause mark stands between two spaces.
      if (letter == ' ' && (places.isEmpty || _endsWithSpace)) continue;
      _endsWithSpace = letter == ' ';
      buffer.write(letter);
      places.add(index);
    }
    letters = buffer.toString();
  }

  final Ayah ayah;
  final places = <int>[];
  late final String letters;
  bool _endsWithSpace = false;
}

const _tatweel = '\u0640';
const _hamzaAbove = '\u0654';

/// The small circle over a letter that is written and not said. In the copy it stands for such an alef.
const _silentSign = '\u06DF';

/// The small letters of the Mushaf: alef, waw, yeh, yeh and noon.
const _small = '\u0670\u06E5\u06E6\u06E7\u06E8';

/// What each sign is in the copy. The signs that are not here are left out.
final _letters = {
  ' ': ' ',
  for (final letter in 'ءابتثجحخدذرزسشصضطظعغفقكلمنهوية$_small'.split(''))
    letter: letter,
  for (final alef in ['أ', 'إ', 'آ', '\u0671']) alef: 'ا',
  'ؤ': 'و',
  'ئ': 'ي',
  'ى': 'ي',
};

/// The forms in the Mushaf of a letter that was typed.
String _formsOf(String letter) => switch (letter) {
  'ا' || 'أ' || 'إ' || 'آ' || '\u0671' => '(?:ء?[ا\u06DF]|[وي]?\u0670|ء)',
  'و' => '[و\u06E5]',
  'ؤ' => '[و\u06E5ء]',
  'ي' => '[ي\u06E6\u06E7]',
  'ئ' => '[ي\u06E6\u06E7ء]',
  'ى' => '[يا\u06E6]',
  'ء' => '[ءوي]',
  'ة' || 'ه' => '[هةت]',
  'ن' => '[ن\u06E8]',
  _ => letter,
};

/// Written as a word of their own today, and joined to the next word in the Mushaf.
const _joined = {'يا', 'ويا', 'ها'};

final _typed = RegExp('[ء-غف-ي\u0671]');

RegExp _patternOf(String query) {
  final words = query
      .split(RegExp(r'\s+'))
      .map((word) => _typed.allMatches(word).map((m) => m[0]!).join())
      .where((word) => word.isNotEmpty)
      .toList();
  // Between two letters the Mushaf can have a small one, a hamza or a silent alef, that is not typed.
  const between = '[$_small$_silentSign\u0621]*';
  final pattern = StringBuffer();
  for (final (index, word) in words.indexed) {
    if (index > 0) {
      final isJoined = _joined.contains(words[index - 1]);
      pattern.write(isJoined ? '$between ?' : '$between ');
    }
    for (final (place, letter) in word.split('').indexed) {
      if (place > 0) pattern.write(between);
      // "الليل" and "اللذين" have one lam in the Mushaf.
      final isSecondLam =
          letter == 'ل' &&
          place > 0 &&
          word[place - 1] == 'ل' &&
          place + 1 < word.length &&
          'ياأذ'.contains(word[place + 1]);
      // The alef after the waw of a plural is not always there.
      final isLastAlef =
          letter == 'ا' &&
          place > 1 &&
          place == word.length - 1 &&
          word[place - 1] == 'و';
      pattern
        ..write(isSecondLam ? 'ل' : _formsOf(letter))
        ..write(isSecondLam || isLastAlef ? '?' : '');
    }
  }
  return RegExp(pattern.toString());
}
