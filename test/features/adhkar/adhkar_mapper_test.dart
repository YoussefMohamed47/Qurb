import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';

import 'adhkar_files.dart';

/// The letters alone, without what the Uthmani script writes in another way: the alef, the ya, the hamza,
/// and how many lams follow each other.
String letters(String text) => text
    .replaceAll(RegExp('[^بتثجحخدذرزسشصضطظعغفقكلمنهوة]'), '')
    .replaceAll(RegExp('ل+'), 'ل');

void main() {
  final book = readBook();
  final source = {
    for (final chapter
        in (jsonDecode(readAsset('adhkar/hisn.json')) as Map)['chapters']
            as List)
      for (final dhikr in chapter['adhkar'] as List)
        dhikr['id'] as int: dhikr['text'] as String,
  };
  final adhkar = [for (final chapter in book.chapters) ...chapter.adhkar];

  test('every ayah inside a dhikr has the words that the book quotes', () {
    for (final dhikr in adhkar) {
      final shown = dhikr.parts.where((part) => part.kind == PartKind.quran);
      if (shown.isEmpty) continue;
      final quoted = RegExp(
        r'\{(.*?)\}',
      ).allMatches(source[dhikr.id]!).map((match) => letters(match[1]!));
      expect(
        shown.map((part) => letters(part.text)),
        quoted,
        reason: '${dhikr.id}',
      );
    }
  });

  test('the 15 adhkar with an ayah show it from the Quran file', () {
    final quoting = adhkar.where(
      (dhikr) => dhikr.parts.any((part) => part.kind == PartKind.quran),
    );
    expect(quoting, hasLength(15));
  });

  test('nothing else of the text changes', () {
    for (final dhikr in adhkar) {
      final shown = dhikr.parts
          .where((part) => part.kind != PartKind.quran)
          .map(
            (part) => part.kind == PartKind.mark ? '⟦${part.text}⟧' : part.text,
          )
          .join();
      final hasAyah = dhikr.parts.any((part) => part.kind == PartKind.quran);
      final text = source[dhikr.id]!;
      expect(
        shown,
        hasAyah ? text.replaceAll(RegExp(r'\{.*?\}'), '') : text,
        reason: '${dhikr.id}',
      );
    }
  });

  test('a chapter is closed until it is reviewed', () {
    final closed = readBook(reviewed: '[]');
    expect(closed.chapters.where((chapter) => chapter.isReviewed), isEmpty);
    expect(closed.others, isEmpty);
    expect(closed.waitingCount, 132);
  });

  test('a reviewed chapter with its own card is not listed again', () {
    expect(book.others.map((chapter) => chapter.id), [96]);
  });
}
