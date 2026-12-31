import 'dart:io';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/features/prayer/data/now_bar_status_mapper.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/pages/prayer_page.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/prayer/presentation/widgets/sky_painter.dart';

import 'now_bar_test.dart' show buildCubit, nativeStatus;

class _MockRepository extends Mock implements NowBarRepository {}

const _res = 'android/app/src/main/res';

Future<void> _open(WidgetTester tester, NowBarStatus status) async {
  tester.view
    ..physicalSize = const Size(384, 832)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _MockRepository();
  when(() => repository.changes).thenAnswer((_) => const Stream.empty());
  when(repository.getStatus).thenAnswer((_) async => Right(status));
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => buildCubit(repository)..load(),
      child: const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: PrayerPage(),
        ),
      ),
    ),
  );
  await tester.pump();
}

NowBarStatus _status({String? current}) => statusFromMap(
  nativeStatus(
    state: {
      'current': current,
      'next': 'MAGHRIB',
      'isJumuah': false,
      'isNextJumuah': false,
      'nextAt': 2000,
      'changesAt': 1600,
    },
  ),
);

Finder _sky(Prayer prayer) => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.painter is SkyPainter &&
      (widget.painter! as SkyPainter).prayer == prayer,
);

void main() {
  test('the sky colours are the same as those of the widgets', () {
    final xml = File('$_res/values/sky.xml').readAsStringSync();
    for (final prayer in Prayer.values) {
      final array = RegExp(
        '<array name="sky_${prayer.name}">(.*?)</array>',
        dotAll: true,
      ).firstMatch(xml)![1]!;
      expect(prayer.sky, [
        for (final item in RegExp('#([0-9A-F]{6})').allMatches(array))
          Color(int.parse('FF${item[1]}', radix: 16)),
      ], reason: prayer.name);
    }
  });

  test('the skyline is the same as that of the widgets', () {
    final xml = File('$_res/drawable/skyline.xml').readAsStringSync();
    expect(xml, contains('android:pathData="$skylinePath"'));
  });

  testWidgets('no line of sky shows where the ground starts', (tester) async {
    const ground = Color(0xFF4E2503);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: const ColoredBox(
          color: ground,
          child: Align(
            alignment: Alignment.topLeft,
            // Text heights are rarely whole pixels.
            child: CustomPaint(
              painter: SkyPainter(Prayer.asr),
              size: Size(390, 300.4),
            ),
          ),
        ),
      ),
    );
    final box =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final pixel = await tester.runAsync(() async {
      final image = await box.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      // Between two buildings, on the row that the sky covers only partly.
      final at = (300 * image.width + 110) * 4;
      return [for (var i = 0; i < 3; i++) data!.getUint8(at + i)];
    });
    expect(pixel, [0x4E, 0x25, 0x03]);
  });

  testWidgets('the sky and the bars follow the next prayer', (tester) async {
    await _open(tester, _status());
    expect(_sky(Prayer.maghrib), findsOneWidget);
    expect(
      tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .map((bar) => bar.value),
      [1, .4],
    );
    expect(find.text('حان الآن وقت'), findsNothing);
  });

  testWidgets('the date leaves out its hidden parts', (tester) async {
    await _open(tester, _status());
    expect(find.text('الخميس  |  ٢٢ رجب ١٤٤٨'), findsOneWidget);
  });

  testWidgets('the adhan state keeps the sky of its prayer', (tester) async {
    await _open(tester, _status(current: 'ASR'));
    expect(_sky(Prayer.asr), findsOneWidget);
    expect(find.text('حان الآن وقت'), findsOneWidget);
  });

  group('on a Friday morning', () {
    final fajr = StripItem(
      prayer: Prayer.fajr,
      isJumuah: false,
      at: DateTime(2027, 1, 1, 5, 18),
      progress: 100,
    );
    final jumuah = StripItem(
      prayer: Prayer.dhuhr,
      isJumuah: true,
      at: DateTime(2027, 1, 1, 11, 58),
      progress: 10,
    );
    final status = _status().copyWith(
      strip: [fajr, jumuah],
      prayer: CurrentPrayer(
        current: null,
        next: Prayer.dhuhr,
        isJumuah: true,
        isNextJumuah: true,
        nextAt: jumuah.at,
        changesAt: jumuah.at,
      ),
    );

    testWidgets('Dhuhr is called الجمعة in the title and in its row', (
      tester,
    ) async {
      await _open(tester, status);
      expect(find.text('الجُمُعة'), findsNWidgets(2));
      expect(find.text('الظُّهْر'), findsNothing);
    });

    testWidgets('sunrise and Duha stay out until they are chosen', (
      tester,
    ) async {
      await _open(tester, status);
      expect(find.text('الشروق'), findsNothing);
      expect(find.text('الضحى'), findsNothing);
    });

    testWidgets('chosen, they sit between Fajr and Dhuhr with their bars', (
      tester,
    ) async {
      await _open(
        tester,
        status.copyWith(
          extraTimes: [
            ExtraItem(
              extra: ExtraTime.sunrise,
              at: DateTime(2027, 1, 1, 6, 50),
              progress: 100,
            ),
            ExtraItem(
              extra: ExtraTime.duha,
              at: DateTime(2027, 1, 1, 7, 15),
              progress: 60,
            ),
          ],
        ),
      );
      final tops = [
        for (final time in ['٥:١٨ ص', '٦:٥٠ ص', '٧:١٥ ص', '١١:٥٨ ص'])
          tester.getTopLeft(find.text(time)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(
        tester
            .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .map((bar) => bar.value),
        [1, 1, .6, .1],
      );
    });
  });

  testWidgets('without a place the page asks for it', (tester) async {
    await _open(
      tester,
      statusFromMap(nativeStatus()).copyWith(hasLocation: false, strip: []),
    );
    expect(find.text('حدّد مكاني'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}
