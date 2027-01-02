import 'dart:math';

import 'package:flutter/material.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';

/// One page, line by line as it is printed. It is drawn at a fixed size and then scaled to the space, so the
/// lines always break and fill as in the print.
class MushafSheet extends StatelessWidget {
  const MushafSheet({
    required this.mushaf,
    required this.page,
    required this.colors,
    this.chosen,
    this.marks = const {},
    this.onChosen,
    super.key,
  });

  final Mushaf mushaf;
  final MushafPage page;
  final MushafColors colors;

  /// The ayah in another colour.
  final AyahRef? chosen;

  /// The colours behind the numbers of the marked ayat.
  final Map<AyahRef, Color> marks;

  /// A long press on a word of an ayah.
  final ValueChanged<AyahRef>? onChosen;

  static const _linesOfPage = 15;
  static const _fontSize = 40.0;

  /// The widest line of all the fonts is 16.15 times the font size. Measured in the font files.
  static const _width = _fontSize * 16.25;

  /// The fonts need 1.8 times their size.
  static const _lineHeight = _fontSize * 1.8;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'صفحة ${arabicDigits(page.number)}',
    // The words are signs of a font, which a screen reader cannot say.
    excludeSemantics: true,
    child: MediaQuery.withNoTextScaling(
      child: LayoutBuilder(
        builder: (context, space) {
          final lineHeight = max(
            _lineHeight,
            _width * space.maxHeight / space.maxWidth / _linesOfPage,
          );
          return FittedBox(
            child: SizedBox(
              width: _width,
              height: lineHeight * _linesOfPage,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final line in page.lines)
                    SizedBox(height: lineHeight, child: _line(line)),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  /// The last sign of an ayah is its number.
  bool _isNumber(AyahPart part, int index) =>
      index == part.words.length - 1 &&
      page.lines
              .whereType<AyatLine>()
              .expand((line) => line.parts)
              .lastWhere((other) => other.ayah == part.ayah) ==
          part;

  Widget _line(MushafLine line) => switch (line) {
    SurahLine(:final surah) => _SurahTitle(mushaf.surah(surah).name, colors),
    BasmalaLine() => _Line(
      isCentered: true,
      children: [
        for (final word in mushaf.basmala)
          MushafWord(
            word,
            page: Mushaf.basmalaPage,
            size: _fontSize,
            color: colors.ink,
          ),
      ],
    ),
    AyatLine(:final parts, :final isCentered) => _Line(
      isCentered: isCentered,
      children: [
        for (final part in parts)
          for (final (index, word) in part.words.indexed)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: onChosen == null ? null : () => onChosen!(part.ayah),
              // The whole height of the line can be pressed.
              child: Align(
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _isNumber(part, index)
                        ? marks[part.ayah]?.withValues(alpha: .6)
                        : null,
                    borderRadius: BorderRadius.circular(_fontSize / 4),
                  ),
                  child: MushafWord(
                    word,
                    page: page.number,
                    size: _fontSize,
                    color: part.ayah == chosen ? colors.chosen : colors.ink,
                  ),
                ),
              ),
            ),
      ],
    ),
  };
}

class _Line extends StatelessWidget {
  const _Line({required this.children, required this.isCentered});

  final List<Widget> children;
  final bool isCentered;

  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.rtl,
    mainAxisAlignment: isCentered
        ? MainAxisAlignment.center
        : MainAxisAlignment.spaceBetween,
    // A full line gets its gaps from the width. In a centered one the words would touch.
    spacing: isCentered ? MushafSheet._fontSize * .15 : 0,
    children: children,
  );
}

/// One word, in the font of its [page].
class MushafWord extends StatelessWidget {
  const MushafWord(
    this.word, {
    required this.page,
    required this.size,
    required this.color,
    super.key,
  });

  final String word;
  final int page;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    word,
    textDirection: TextDirection.rtl,
    style: TextStyle(
      fontFamily: AppFonts.mushafPage(page),
      fontSize: size,
      color: color,
    ),
  );
}

class _SurahTitle extends StatelessWidget {
  const _SurahTitle(this.name, this.colors);

  final String name;
  final MushafColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.line.withValues(alpha: .2),
        border: Border.all(color: colors.line, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: FittedBox(
        child: Text(
          'سورة $name',
          style: TextStyle(
            fontFamily: AppFonts.display,
            fontWeight: FontWeight.w700,
            fontSize: 32,
            height: 1.6,
            color: colors.ink,
          ),
        ),
      ),
    );
  }
}
