/// The number of a surah and of an ayah in it.
typedef AyahRef = ({int surah, int ayah});

class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.ayatCount,
    required this.isMeccan,
    required this.page,
  });

  final int number;
  final String name;
  final int ayatCount;
  final bool isMeccan;

  /// The page it begins on.
  final int page;
}

/// A part of the Quran, one of thirty. It can begin in the middle of its [page].
class Juz {
  const Juz({required this.number, required this.start, required this.page});

  final int number;
  final AyahRef start;
  final int page;
}

/// The words of one ayah on one line.
class AyahPart {
  const AyahPart(this.ayah, this.words);

  final AyahRef ayah;

  /// Signs of the font of the page, one item for each word. They are not readable text.
  final List<String> words;
}

sealed class MushafLine {
  const MushafLine();
}

class SurahLine extends MushafLine {
  const SurahLine(this.surah);

  final int surah;
}

class BasmalaLine extends MushafLine {
  const BasmalaLine();
}

class AyatLine extends MushafLine {
  const AyatLine(this.parts, {required this.isCentered});

  final List<AyahPart> parts;
  final bool isCentered;

  Iterable<String> get words => parts.expand((part) => part.words);
}

class MushafPage {
  const MushafPage(this.number, this.lines);

  final int number;
  final List<MushafLine> lines;

  /// Every page begins with a new ayah.
  AyahRef get firstAyah => lines.whereType<AyatLine>().first.parts.first.ayah;

  /// Every ayah of the page once. No ayah is on two pages.
  Set<AyahRef> get ayat => {
    for (final line in lines.whereType<AyatLine>())
      for (final part in line.parts) part.ayah,
  };

  /// The words of one ayah, from all its lines.
  List<String> wordsOf(AyahRef ayah) => [
    for (final line in lines.whereType<AyatLine>())
      for (final part in line.parts)
        if (part.ayah == ayah) ...part.words,
  ];

  bool get hasBasmala => lines.any((line) => line is BasmalaLine);
}

/// The Madinah Mushaf, page by page as it is printed.
class Mushaf {
  const Mushaf({required this.surahs, required this.juz, required this.pages});

  /// The basmala above a surah is drawn with the words of 1:1, so with the font of this page.
  static const basmalaPage = 1;
  static const _basmalaWords = 4;

  final List<Surah> surahs;
  final List<Juz> juz;
  final List<MushafPage> pages;

  MushafPage page(int number) => pages[number - 1];

  Surah surah(int number) => surahs[number - 1];

  /// Without the sign of the end of the ayah.
  List<String> get basmala => page(
    basmalaPage,
  ).lines.whereType<AyatLine>().first.words.take(_basmalaWords).toList();

  /// The page that [ayah] begins on, or null when there is no such ayah.
  int? pageOf(AyahRef ayah) {
    for (final page in pages) {
      for (final line in page.lines.whereType<AyatLine>()) {
        if (line.parts.any((part) => part.ayah == ayah)) return page.number;
      }
    }
    return null;
  }

  /// The juz of the first ayah of a page.
  Juz juzOf(int page) {
    final first = this.page(page).firstAyah;
    return juz.lastWhere(
      (juz) =>
          juz.start.surah < first.surah ||
          juz.start.surah == first.surah && juz.start.ayah <= first.ayah,
    );
  }
}
