const _digits = '٠١٢٣٤٥٦٧٨٩';

String arabicDigits(Object value) => value.toString().replaceAllMapped(
  RegExp('[0-9]'),
  (m) => _digits[int.parse(m[0]!)],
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
