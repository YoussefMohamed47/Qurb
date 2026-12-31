import 'package:flutter/material.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';

/// A prayer name in large lettering, with room for the tallest marks (the shadda and damma of
/// "الظُّهْر") inside its own box.
class PrayerTitle extends StatelessWidget {
  const PrayerTitle(this.prayer, {this.size = 84, super.key});

  final Prayer prayer;
  final double size;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: size * .4),
    child: Text(
      prayer.arabicName,
      maxLines: 1,
      style: TextStyle(
        fontFamily: AppFonts.display,
        fontWeight: FontWeight.w700,
        fontSize: size,
        height: 1.6,
      ),
    ),
  );
}
