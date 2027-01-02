import 'package:qurb/features/quran/domain/tafsir.dart';

/// Reads a tafsir file of Quranpedia. It gives each ayah the printed pages that speak about it.
///
/// Throws a [FormatException] when it is another book than [id], or when it does not have [ayatCount] ayat.
List<TafsirSurah> quranpediaTafsir(
  Object? json, {
  required int id,
  required int ayatCount,
}) {
  final file = json! as Map<String, Object?>;
  if ('${(file['book']! as Map)['id']}' != '$id') {
    throw const FormatException('Another book');
  }
  final entries = (file['ayahs']! as List).cast<Map<String, Object?>>();
  final bySurah = <int, Map<int, List<Object?>>>{};
  for (final entry in entries) {
    (bySurah[entry['surah']! as int] ??= {})[entry['ayah']! as int] =
        entry['content']! as List;
  }
  final count = bySurah.values.fold(0, (sum, ayat) => sum + ayat.length);
  if (count != ayatCount || entries.length != ayatCount) {
    throw FormatException('$count ayat');
  }
  return [
    for (var surah = 1; surah <= bySurah.length; surah++)
      _surah(surah, bySurah[surah]!),
  ];
}

TafsirSurah _surah(int number, Map<int, List<Object?>> contents) {
  final texts = <TafsirText>[];
  // Ayat that share a printed page repeat it in the file.
  final places = <(String, Object?, Object?), int>{};
  final ayat = <List<int>>[];
  for (var ayah = 1; ayah <= contents.length; ayah++) {
    ayat.add([
      for (final page in contents[ayah]!.cast<Map<String, Object?>>())
        places.putIfAbsent(
          (page['text']! as String, page['part'], page['page']),
          () {
            texts.add(_page(page));
            return texts.length - 1;
          },
        ),
    ]);
  }
  return TafsirSurah(number: number, texts: texts, ayat: ayat);
}

TafsirText _page(Map<String, Object?> page) {
  final (body, notes) = partsOfHtml(page['text']! as String);
  return TafsirText(
    body: body,
    notes: notes,
    volume: int.tryParse('${page['part']}'),
    page: int.tryParse('${page['page']}'),
  );
}

final _token = RegExp('<[^>]*>|[^<]+');
final _tag = RegExp(r'^<(/?)(\w+)');

/// The text of a page and its footnotes. An unknown tag loses its look and never its words.
(List<TafsirPart> body, List<TafsirPart> notes) partsOfHtml(String html) {
  final body = _Parts();
  final notes = _Parts();
  var current = body;
  // Whether each open span holds words of the Quran.
  final spans = <bool>[];
  var isBold = false;
  var isVerse = false;
  for (final match in _token.allMatches(html)) {
    final token = match[0]!;
    final tag = _tag.firstMatch(token);
    if (tag == null) {
      current.add(
        _unescaped(token),
        spans.contains(true)
            ? TafsirStyle.ayah
            : isVerse
            ? TafsirStyle.verse
            : isBold
            ? TafsirStyle.bold
            : TafsirStyle.plain,
      );
      continue;
    }
    final isEnd = tag[1]!.isNotEmpty;
    switch (tag[2]) {
      case 'br':
        current.newLine(force: true);
      case 'span':
        if (!isEnd) {
          spans.add(token.contains('book-ayah'));
        } else if (spans.isNotEmpty) {
          spans.removeLast();
        }
      case 'strong':
        isBold = !isEnd;
      case 'h3':
        current.newLine();
        isBold = !isEnd;
      case 'table':
        current.newLine();
        isVerse = !isEnd;
      case 'td' when isEnd:
        // The gap between the two halves of a line of a poem.
        current.add('\u2003\u2003', TafsirStyle.verse);
      case 'tr' || 'p' || 'hr':
        current.newLine();
      case 'div':
        current = isEnd ? body : notes;
    }
  }
  return (body.parts, notes.parts);
}

String _unescaped(String text) => text
    .replaceAll('\r', ' ')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&amp;', '&');

class _Parts {
  final parts = <TafsirPart>[];

  bool get _isAtLineStart => parts.isEmpty || parts.last.text.endsWith('\n');

  void add(String text, TafsirStyle style) {
    final line = _isAtLineStart ? text.trimLeft() : text;
    if (line.isEmpty) return;
    if (parts.isNotEmpty && parts.last.style == style) {
      parts.last = (text: parts.last.text + line, style: style);
    } else {
      parts.add((text: line, style: style));
    }
  }

  /// Ends the line. Only a [force]d one also leaves an empty line, and never two.
  void newLine({bool force = false}) {
    if (parts.isEmpty || parts.last.text.endsWith('\n\n')) return;
    if (_isAtLineStart && !force) return;
    parts.last = (text: '${parts.last.text}\n', style: parts.last.style);
  }
}
