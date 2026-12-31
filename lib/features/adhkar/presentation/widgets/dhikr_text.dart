import 'package:flutter/material.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';

/// The text of the book. An ayah has its own font, and the footnote marks are small.
class DhikrText extends StatelessWidget {
  const DhikrText(this.parts, {this.size = 22, super.key});

  final List<TextPart> parts;
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final part in parts)
          switch (part.kind) {
            PartKind.book => TextSpan(text: part.text),
            PartKind.quran => TextSpan(
              text: part.text,
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontWeight: FontWeight.w700,
                fontSize: size + 2,
                height: 2.1,
              ),
            ),
            PartKind.mark => TextSpan(
              text: '(${arabicDigits(part.text)})',
              style: TextStyle(fontSize: size * .6, color: AppColors.muted),
            ),
          },
      ],
    ),
    style: TextStyle(fontSize: size, height: 1.9),
  );
}

/// The footnotes as printed, numbered like their marks in the text.
class DhikrNotes extends StatelessWidget {
  const DhikrNotes(this.notes, {super.key});

  final List<String> notes;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      for (final (index, note) in notes.indexed)
        Text(
          '(${arabicDigits(index + 1)}) $note',
          style: const TextStyle(fontSize: 15, height: 1.8),
        ),
    ],
  );
}
