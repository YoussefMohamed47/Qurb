import 'package:flutter/material.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';

/// Domes and minarets standing on y = 0. A copy of `res/drawable/skyline.xml`, which the widgets
/// use. A test keeps the two the same.
const skylinePath =
    'M0 0V-14H18V-30H40V-20H58V-38H84V-24H100V0z '
    'M118 0V-88H115V-93H118V-122H115V-127H118V-140Q123 -146 124 -158Q125 -146 130 -140V-127H133V-122H130V-93H133V-88H130V0z '
    'M130 0V-34H146V-52C146 -80 184 -84 190 -106C196 -84 234 -80 234 -52V-34H250V0z '
    'M250 0V-64H247V-69H250V-90Q255 -96 256 -106Q257 -96 262 -90V-69H265V-64H262V0z '
    'M262 0V-22H282V-34H306V-18H326V-44H346V-26H368V-34H390V0z '
    'M189 -106V-118H191V-106z';

/// The sky of [prayer] over a skyline, with the ground at the bottom edge.
class SkyPainter extends CustomPainter {
  const SkyPainter(this.prayer);

  final Prayer prayer;

  static const _rings = [379.0, 268.0, 178.0, 89.0];
  static const _sunRadius = 22.0;
  static const _sunAboveGround = 89.0;
  static const _skylineWidth = 390.0;
  static final _skyline = _parse(skylinePath);

  @override
  void paint(Canvas canvas, Size size) {
    final colors = prayer.sky;
    final sun = Offset(size.width * .236, size.height - _sunAboveGround);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawColor(colors.first, BlendMode.src);
    for (final (index, radius) in _rings.indexed) {
      canvas.drawCircle(sun, radius, Paint()..color = colors[index + 1]);
    }
    if (prayer == Prayer.isha) {
      canvas.drawPath(_crescent(sun), Paint()..color = AppColors.skyMoon);
    } else {
      canvas.drawCircle(sun, _sunRadius, Paint()..color = AppColors.skySun);
    }
    final ground = Paint()..color = colors.last;
    for (var x = 0.0; x < size.width; x += _skylineWidth) {
      canvas.drawPath(_skyline.shift(Offset(x, size.height)), ground);
    }
    canvas
      ..restore()
      // Covers the last row of pixels, which would show a line of sky above the ground.
      ..drawRect(Rect.fromLTWH(0, size.height - 1, size.width, 2), ground);
  }

  static Path _crescent(Offset center) => Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: center, radius: _sunRadius)),
    Path()..addOval(
      Rect.fromCircle(center: center + const Offset(6, -2), radius: 17.8),
    ),
  );

  /// Reads the few absolute commands that [skylinePath] uses.
  static Path _parse(String data) {
    final path = Path();
    var x = 0.0;
    var y = 0.0;
    for (final match in RegExp('([MHVQCz])([^MHVQCz]*)').allMatches(data)) {
      final n = [
        for (final number in RegExp(r'-?[\d.]+').allMatches(match[2]!))
          double.parse(number[0]!),
      ];
      switch (match[1]) {
        case 'M':
          path.moveTo(x = n[0], y = n[1]);
        case 'H':
          path.lineTo(x = n[0], y);
        case 'V':
          path.lineTo(x, y = n[0]);
        case 'Q':
          path.quadraticBezierTo(n[0], n[1], x = n[2], y = n[3]);
        case 'C':
          for (var i = 0; i < n.length; i += 6) {
            path.cubicTo(
              n[i],
              n[i + 1],
              n[i + 2],
              n[i + 3],
              x = n[i + 4],
              y = n[i + 5],
            );
          }
        case 'z':
          path.close();
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(SkyPainter old) => old.prayer != prayer;
}
