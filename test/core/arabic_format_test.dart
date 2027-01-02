import 'package:flutter_test/flutter_test.dart';
import 'package:qurb/core/format/arabic_format.dart';

void main() {
  test('the thirty parts have their names', () {
    expect([1, 10, 11, 12, 19, 20, 21, 23, 30].map(arabicOrdinal), [
      'الأول',
      'العاشر',
      'الحادي عشر',
      'الثاني عشر',
      'التاسع عشر',
      'العشرون',
      'الحادي والعشرون',
      'الثالث والعشرون',
      'الثلاثون',
    ]);
  });

  test('a number typed with Arabic digits is read', () {
    expect(parseNumber(' ٦٠٤ '), 604);
  });

  test('a number typed with Latin digits is read', () {
    expect(parseNumber('53'), 53);
  });

  test('a text that is not a number is no number', () {
    expect(parseNumber('صفحة'), isNull);
  });
}
