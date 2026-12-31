import 'package:flutter/material.dart';
import 'package:qurb/core/theme/app_theme.dart';

/// The day as an arc from Fajr on the right to Isha on the left, with the sun at the present time.
class SkyArc extends StatelessWidget {
  const SkyArc({required this.times, required this.ground, super.key});

  final List<DateTime> times;
  final Color ground;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 120),
      painter: _SkyArcPainter(times, DateTime.now(), ground),
    ),
  );
}

class _SkyArcPainter extends CustomPainter {
  _SkyArcPainter(this.times, this.now, this.ground);

  final List<DateTime> times;
  final DateTime now;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * .95, size.height * .87);
    final control = Offset(size.width * .5, -size.height * .53);
    final end = Offset(size.width * .05, size.height * .87);
    Offset point(double t) =>
        start * ((1 - t) * (1 - t)) +
        control * (2 * t * (1 - t)) +
        end * (t * t);

    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * .87)
        ..quadraticBezierTo(
          size.width / 2,
          size.height * .7,
          size.width,
          size.height * .87,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = ground,
    );

    final soft = Paint()..color = Colors.white.withValues(alpha: .7);
    for (var i = 0; i <= 44; i++) {
      canvas.drawCircle(point(i / 44), 1.1, soft);
    }
    if (times.length < 2) return;

    final total = times.last.difference(times.first).inSeconds;
    double place(DateTime time) =>
        (time.difference(times.first).inSeconds / total).clamp(0, 1).toDouble();
    for (final time in times) {
      canvas.drawCircle(point(place(time)), 4.5, Paint()..color = Colors.white);
    }
    final sun = point(place(now));
    canvas
      ..drawCircle(
        sun,
        23,
        Paint()..color = AppColors.sun.withValues(alpha: .3),
      )
      ..drawCircle(sun, 13, Paint()..color = AppColors.sun);
  }

  @override
  bool shouldRepaint(_SkyArcPainter old) =>
      old.now != now || old.times != times || old.ground != ground;
}
