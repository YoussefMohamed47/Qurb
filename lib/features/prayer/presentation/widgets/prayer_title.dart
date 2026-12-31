import 'package:flutter/material.dart';
import 'package:qurb/core/theme/app_theme.dart';

/// A prayer name in large lettering, with room for the tallest marks (the shadda and damma of
/// "الظُّهْر") inside its own box.
class PrayerTitle extends StatelessWidget {
  const PrayerTitle(this.name, {this.size = 84, super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: size * .4),
    child: Text(
      name,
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
