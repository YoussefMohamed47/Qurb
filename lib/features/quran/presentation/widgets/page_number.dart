import 'package:flutter/material.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';

/// The number of a page in our own small ornament: a double line between two diamonds.
class PageNumber extends StatelessWidget {
  const PageNumber(this.number, {required this.colors, super.key});

  final int number;
  final MushafColors colors;

  @override
  Widget build(BuildContext context) {
    final diamond = Transform.rotate(
      angle: .785,
      child: Container(width: 7, height: 7, color: colors.line),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        diamond,
        Container(
          padding: const EdgeInsets.all(2),
          decoration: ShapeDecoration(
            shape: StadiumBorder(side: BorderSide(color: colors.line)),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: ShapeDecoration(
              shape: StadiumBorder(side: BorderSide(color: colors.line)),
            ),
            child: Text(
              arabicDigits(number),
              style: TextStyle(fontSize: 14, color: colors.ink),
            ),
          ),
        ),
        diamond,
      ],
    );
  }
}
