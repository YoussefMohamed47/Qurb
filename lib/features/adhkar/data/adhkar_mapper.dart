import 'dart:convert';

import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';

/// An ayah between braces, or a footnote mark.
final _special = RegExp(r'\{[^{}]*\}|⟦(\d+)⟧');

/// Builds the book from its three files. The ayat inside the adhkar come from the [quran] file, so
/// the app has one Quran text.
AdhkarBook bookFromFiles({
  required String book,
  required String reviewed,
  required String quran,
}) {
  final json = jsonDecode(book) as Map<String, dynamic>;
  final reviewedIds = (jsonDecode(reviewed) as List).cast<int>().toSet();
  final ayat = _readAyat(quran);
  return AdhkarBook(
    title: json['book'] as String,
    author: json['author'] as String,
    chapters: [
      for (final chapter in (json['chapters'] as List).cast<Map>())
        Chapter(
          id: chapter['id'] as int,
          title: chapter['title'] as String,
          introParts: _parts(chapter['text'] as String, const [], ayat),
          introNotes: (chapter['notes'] as List).cast<String>(),
          adhkar: [
            for (final dhikr in (chapter['adhkar'] as List).cast<Map>())
              Dhikr(
                id: dhikr['id'] as int,
                parts: _parts(
                  dhikr['text'] as String,
                  (dhikr['quran'] as List? ?? const []).cast<Map>(),
                  ayat,
                ),
                notes: (dhikr['notes'] as List).cast<String>(),
                count: dhikr['count'] as int,
                grading: Grading.values.byName(dhikr['grading'] as String),
                dorar: dhikr['dorar'] as String?,
              ),
          ],
          isReviewed: reviewedIds.contains(chapter['id']),
        ),
    ],
  );
}

Map<(int, int), String> _readAyat(String quran) {
  final ayat = <(int, int), String>{};
  for (final line in const LineSplitter().convert(quran)) {
    if (line.split('|') case [final surah, final ayah, final text]) {
      ayat[(int.parse(surah), int.parse(ayah))] = text;
    }
  }
  return ayat;
}

/// The text of the book as it is, except that each quoted ayah is replaced by its Tanzil text. Braces
/// without a reference only name a surah, and stay.
List<TextPart> _parts(
  String text,
  List<Map> references,
  Map<(int, int), String> ayat,
) {
  final parts = <TextPart>[];
  void add(PartKind kind, String value) {
    if (value.isNotEmpty) parts.add(TextPart(kind, value));
  }

  var ayahCount = 0;
  var end = 0;
  for (final match in _special.allMatches(text)) {
    final mark = match[1];
    if (mark == null && references.isEmpty) continue;
    add(PartKind.book, text.substring(end, match.start));
    end = match.end;
    if (mark != null) {
      add(PartKind.mark, mark);
    } else {
      add(PartKind.quran, _quoted(references[ayahCount++], ayat));
    }
  }
  add(PartKind.book, text.substring(end));
  if (ayahCount != references.length) {
    throw const FormatException('A Quran reference has no place in the text');
  }
  return parts;
}

String _quoted(Map reference, Map<(int, int), String> ayat) {
  final surah = reference['surah'] as int;
  final from = reference['from'] as int;
  final to = reference['to'] as int;
  final range = (reference['words'] as List?)?.cast<int>();
  final shown = <String>[];
  var place = 0;
  for (var number = from; number <= to; number++) {
    final words = _withoutBasmala(surah, number, ayat).split(' ');
    for (final word in words) {
      place++;
      if (range == null || (place >= range[0] && place <= range[1])) {
        shown.add(word);
      }
    }
    if (from != to) shown.add('\u06DD${arabicDigits(number)}');
  }
  return '﴿${shown.join(' ')}﴾';
}

/// The file puts the basmala before the first ayah of a surah. The book writes it by itself.
String _withoutBasmala(int surah, int ayah, Map<(int, int), String> ayat) {
  final text = ayat[(surah, ayah)];
  if (text == null) throw FormatException('No ayah $surah:$ayah');
  if (ayah != 1 || surah == 1 || surah == 9) return text;
  final basmala = '${ayat[(1, 1)]} ';
  if (!text.startsWith(basmala)) {
    throw FormatException('No basmala before $surah:1');
  }
  return text.substring(basmala.length);
}
