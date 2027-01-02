import 'package:qurb/features/quran/domain/mushaf.dart';

/// The tafsirs that the user can choose from. Al-Muyassar is in the app, the others are downloaded.
enum TafsirBook {
  muyassar(
    'التفسير الميسر',
    'مجمع الملك فهد لطباعة المصحف الشريف، الإصدار 3.0',
  ),
  saadi(
    'تفسير السعدي',
    'تيسير الكريم الرحمن، مؤسسة الرسالة، عن الموسوعة القرآنية quranpedia.net',
    megabytes: 3,
  ),
  baghawi(
    'تفسير البغوي',
    'معالم التنزيل، دار طيبة، عن الموسوعة القرآنية quranpedia.net',
    megabytes: 4,
  ),
  ibnKathir(
    'تفسير ابن كثير',
    'تفسير القرآن العظيم، دار الكتب العلمية، عن الموسوعة القرآنية quranpedia.net',
    megabytes: 9,
  ),
  qurtubi(
    'تفسير القرطبي',
    'الجامع لأحكام القرآن، دار الكتب المصرية، عن الموسوعة القرآنية quranpedia.net',
    megabytes: 12,
  ),
  tabari(
    'تفسير الطبري',
    'جامع البيان، مؤسسة الرسالة، عن الموسوعة القرآنية quranpedia.net',
    megabytes: 9,
  );

  const TafsirBook(this.title, this.source, {this.megabytes = 0});

  final String title;
  final String source;

  /// The size of its download.
  final int megabytes;
}

enum TafsirStyle {
  plain,

  /// Quran words that need the font of the Complex.
  quranFont,

  /// Quran words in ordinary letters.
  ayah,
  bold,

  /// A line of a poem.
  verse,
}

typedef TafsirPart = ({String text, TafsirStyle style});

/// A piece of a tafsir: the text of an entry, or one printed page of a large book. A page can begin in the
/// middle of a sentence.
class TafsirText {
  const TafsirText({
    required this.body,
    this.notes = const [],
    this.volume,
    this.page,
    this.entry,
  });

  final List<TafsirPart> body;

  /// The footnotes of the printed page.
  final List<TafsirPart> notes;
  final int? volume;
  final int? page;

  /// The ayat that the source itself gives this text to.
  final ({int first, int last})? entry;
}

/// A text, and the chosen ayat that it is the first one for. Without [ayat] it goes on with the text before it.
typedef TafsirReading = ({List<AyahRef> ayat, TafsirText text});

/// The tafsir of one surah.
class TafsirSurah {
  const TafsirSurah({
    required this.number,
    required this.texts,
    required this.ayat,
  });

  final int number;
  final List<TafsirText> texts;

  /// The places in [texts] of each ayah, from the first ayah.
  final List<List<int>> ayat;

  /// The texts of the [chosen] ayat, each text once and in order.
  List<TafsirReading> readingsOf(Iterable<int> chosen) {
    final places = {for (final ayah in chosen) ...ayat[ayah - 1]}.toList()
      ..sort();
    return [
      for (final place in places)
        (
          ayat: [
            for (final ayah in chosen)
              if (ayat[ayah - 1].firstOrNull == place)
                (surah: number, ayah: ayah),
          ],
          text: texts[place],
        ),
    ];
  }
}

/// The readings as plain text, to copy or to share. [title] comes first and the source of [book] last.
String tafsirAsText(
  TafsirBook book,
  List<TafsirReading> readings, {
  required String title,
}) {
  final text = StringBuffer('$title\n');
  for (final (ayat: _, text: TafsirText(:body, :notes)) in readings) {
    text
      ..write('\n')
      ..writeln(body.map(_plain).join().trim());
    if (notes.isNotEmpty) text.writeln(notes.map(_plain).join().trim());
  }
  return (text..write('\nالمصدر: ${book.source}')).toString();
}

/// The font of the Complex draws the brackets of an ayah at two other characters. In any other font those
/// show something else, so the plain text gets the real brackets.
String _plain(TafsirPart part) => part.style == TafsirStyle.quranFont
    ? part.text
          .replaceAll('\u{FD61}', '\u{FD3F}')
          .replaceAll('\u{FD60}', '\u{FD3E}')
    : part.text;
