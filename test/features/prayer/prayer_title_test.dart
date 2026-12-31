import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/prayer/presentation/widgets/prayer_title.dart';

/// The empty frame around the title. Ink in it would touch the text above or below.
const _margin = 60;

void main() {
  setUpAll(() async {
    final font = FontLoader('Amiri')
      ..addFont(rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
    await font.load();
  });

  final names = {
    for (final prayer in Prayer.values) prayer.name: prayer.arabicName,
    'jumuah': Prayer.dhuhr.nameOn(isJumuah: true),
  };
  for (final MapEntry(key: id, value: name) in names.entries) {
    testWidgets('the marks of $id stay inside the title', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: Padding(
                padding: const EdgeInsets.all(_margin * 1.0),
                child: PrayerTitle(name),
              ),
            ),
          ),
        ),
      );
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final rows = await tester.runAsync(() async {
        final image = await box.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final inked = <int>[
          for (var y = 0; y < image.height; y++)
            if ([
              for (var x = 0; x < image.width; x++)
                data!.getUint8((y * image.width + x) * 4 + 3),
            ].any((alpha) => alpha > 0))
              y,
        ];
        return (inked.first, image.height - 1 - inked.last);
      });
      expect(rows!.$1, greaterThanOrEqualTo(_margin), reason: 'top');
      expect(rows.$2, greaterThanOrEqualTo(_margin), reason: 'bottom');
    });
  }
}
