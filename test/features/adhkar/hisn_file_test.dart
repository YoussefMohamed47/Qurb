import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the shape of the adhkar file. `HisnFileTest.kt` holds its checksum.
void main() {
  final book =
      jsonDecode(File('assets/adhkar/hisn.json').readAsStringSync())
          as Map<String, dynamic>;
  final chapters = (book['chapters'] as List).cast<Map<String, dynamic>>();
  final adhkar = [
    for (final chapter in chapters)
      ...(chapter['adhkar'] as List).cast<Map<String, dynamic>>(),
  ];

  test('the 132 chapters are in order', () {
    expect(chapters.map((c) => c['id']), List.generate(132, (i) => i + 1));
  });

  test('every open chapter is in the book', () {
    final open =
        jsonDecode(File('assets/adhkar/reviewed.json').readAsStringSync())
            as List;
    expect(open.toSet(), hasLength(open.length));
    expect(chapters.map((c) => c['id']), containsAll(open));
  });

  test('the 267 adhkar are in order', () {
    expect(adhkar.map((d) => d['id']), List.generate(267, (i) => i + 1));
  });

  test('no chapter is empty', () {
    expect(chapters.where((c) => (c['adhkar'] as List).isEmpty), isEmpty);
  });

  test('every dhikr has a text, a note and a count', () {
    for (final dhikr in adhkar) {
      expect(dhikr['text'], isNotEmpty, reason: '${dhikr['id']}');
      expect(dhikr['notes'], isNotEmpty, reason: '${dhikr['id']}');
      expect(dhikr['count'], greaterThan(0), reason: '${dhikr['id']}');
    }
  });

  test('every note has its mark in the text, in order', () {
    for (final entry in [...chapters, ...adhkar]) {
      final marks = RegExp(
        r'⟦(\d+)⟧',
      ).allMatches(entry['text'] as String).map((m) => int.parse(m[1]!));
      final notes = entry['notes'] as List;
      expect(
        marks,
        List.generate(notes.length, (i) => i + 1),
        reason: '${entry['id']}',
      );
    }
  });

  test('every grading is a known one', () {
    const known = {'sahihayn', 'graded', 'dorar', 'listed', 'none'};
    expect(known.containsAll(adhkar.map((d) => d['grading'])), isTrue);
  });

  test('only a dhikr graded from Dorar has its verdict', () {
    for (final dhikr in adhkar) {
      expect(
        (dhikr['dorar'] as String?)?.isNotEmpty ?? false,
        dhikr['grading'] == 'dorar',
        reason: '${dhikr['id']}',
      );
    }
  });

  test('every Quran reference is in the Tanzil file', () {
    final lines = File('assets/quran/quran-uthmani.txt').readAsLinesSync();
    final known = {for (final l in lines) l.split('|').take(2).join(':')};
    for (final dhikr in adhkar) {
      for (final part in (dhikr['quran'] as List? ?? [])) {
        for (var ayah = part['from'] as int; ayah <= part['to']; ayah++) {
          expect(known, contains('${part['surah']}:$ayah'));
        }
      }
    }
  });

  test('every dhikr that quotes an ayah has its reference', () {
    // 110 only names two surahs to read.
    final quoting = adhkar
        .where((d) => (d['text'] as String).contains('{') && d['id'] != 110)
        .map((d) => d['id']);
    final referring = adhkar.where((d) => d['quran'] != null);
    expect(referring.map((d) => d['id']), quoting);
  });
}
