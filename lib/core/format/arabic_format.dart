const _digits = '٠١٢٣٤٥٦٧٨٩';

String arabicDigits(Object value) => value.toString().replaceAllMapped(
  RegExp('[0-9]'),
  (m) => _digits[int.parse(m[0]!)],
);

/// "الأول" to "الثلاثون", as the thirty parts of the Quran are named.
String arabicOrdinal(int number) {
  const units = [
    'الأول',
    'الثاني',
    'الثالث',
    'الرابع',
    'الخامس',
    'السادس',
    'السابع',
    'الثامن',
    'التاسع',
  ];
  return switch (number) {
    < 10 => units[number - 1],
    10 => 'العاشر',
    11 => 'الحادي عشر',
    < 20 => '${units[number - 11]} عشر',
    20 => 'العشرون',
    21 => 'الحادي والعشرون',
    < 30 => '${units[number - 21]} والعشرون',
    _ => 'الثلاثون',
  };
}

/// The number in [text], typed with Arabic or Latin digits. Null when it is not a number.
int? parseNumber(String text) => int.tryParse(
  text.trim().replaceAllMapped(
    RegExp('[$_digits]'),
    (m) => '${_digits.indexOf(m[0]!)}',
  ),
);

/// For example "٢:٤٨ م".
String formatClock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '${arabicDigits('$hour:$minute')} ${time.hour < 12 ? 'ص' : 'م'}';
}

/// For example "٠:٤٢:١٠". A negative duration shows as zero.
String formatCountdown(Duration left) {
  final seconds = left.isNegative ? 0 : left.inSeconds;
  String two(int value) => value.toString().padLeft(2, '0');
  return arabicDigits(
    '${seconds ~/ 3600}:${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}',
  );
}
