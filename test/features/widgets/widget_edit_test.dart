import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/widgets/data/widget_mapper.dart';
import 'package:qurb/features/widgets/domain/widget_repository.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';
import 'package:qurb/features/widgets/domain/widget_use_cases.dart';
import 'package:qurb/features/widgets/presentation/cubit/widget_edit_cubit.dart';
import 'package:qurb/features/widgets/presentation/pages/widget_edit_page.dart';

class _MockRepository extends Mock implements WidgetRepository {}

/// The same shape as `WidgetSettings.toMap()` in Kotlin.
const _nativeSettings = {
  'style': 'SKY',
  'font': 'AMIRI',
  'fontPercent': '100',
  'textColor': '-1',
  'backgroundColor': '',
  'transparency': '0',
  'cornerRadius': '28',
  'hidden': 'AREA,BARS',
  'extraTimes': '',
};

Map<Object?, Object?> _nativeWidget(int id, String kind) => {
  'id': id,
  'kind': kind,
  'elements': <Object?>['NAME', 'COUNTDOWN', 'AREA', 'PRAYERS', 'BARS'],
  'settings': _nativeSettings,
};

void main() {
  final full = widgetFromMap(_nativeWidget(1, 'FULL'));
  final ring = widgetFromMap(_nativeWidget(2, 'RING'));
  late _MockRepository repository;
  late WidgetEditCubit cubit;

  setUpAll(() => registerFallbackValue(full.settings));

  setUp(() {
    repository = _MockRepository();
    when(repository.getWidgets).thenAnswer((_) async => Right([full, ring]));
    when(
      () => repository.getPicture(any(), any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.save(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    cubit = WidgetEditCubit(
      getWidgets: GetWidgetsUseCase(repository),
      getPicture: GetWidgetPictureUseCase(repository),
      saveWidget: SaveWidgetUseCase(repository),
    );
  });

  tearDown(() => cubit.close());

  test('settings go to the native side as they came', () {
    expect(settingsToMap(full.settings), _nativeSettings);
  });

  test('a signed native colour becomes an ARGB colour', () {
    expect(full.settings.textColor, 0xFFFFFFFF);
  });

  test('glass starts see-through and the sky starts solid', () {
    final glass = full.settings.withStyle(WidgetStyle.glass);
    expect(glass.transparency, 66);
    expect(glass.withStyle(WidgetStyle.sky).transparency, 0);
  });

  test('choosing the same style again keeps its transparency', () {
    final glass = full.settings
        .withStyle(WidgetStyle.glass)
        .copyWith(transparency: 20);
    expect(glass.withStyle(WidgetStyle.glass), glass);
  });

  test('a change stays when moving to another widget and back', () async {
    await cubit.load();
    final changed = full.settings.copyWith(fontPercent: 120);
    await cubit.change(changed);
    await cubit.select(ring.id);
    expect(cubit.state.hasChanges, isFalse);
    await cubit.select(full.id);
    expect(cubit.state.settings, changed);
    expect(cubit.state.hasChanges, isTrue);
  });

  test('nothing is left to save after saving', () async {
    await cubit.load();
    final changed = full.settings.copyWith(cornerRadius: 10);
    await cubit.change(changed);
    expect(await cubit.save(), isTrue);
    verify(() => repository.save(full.id, changed)).called(1);
    expect(cubit.state.hasChanges, isFalse);
  });

  test('a failed save keeps the change', () async {
    when(
      () => repository.save(any(), any()),
    ).thenAnswer((_) async => const Left(NativeFailure('x')));
    await cubit.load();
    await cubit.change(full.settings.copyWith(cornerRadius: 10));
    expect(await cubit.save(), isFalse);
    expect(cubit.state.hasChanges, isTrue);
  });

  test(
    'only the newest change is drawn while a picture is on its way',
    () async {
      await cubit.load();
      clearInteractions(repository);
      final first = Completer<Either<Failure, Uint8List?>>();
      final answers = [
        first.future,
        Future.value(const Right<Failure, Uint8List?>(null)),
      ];
      when(
        () => repository.getPicture(any(), any()),
      ).thenAnswer((_) => answers.removeAt(0));
      final drawing = cubit.change(full.settings.copyWith(fontPercent: 101));
      await cubit.change(full.settings.copyWith(fontPercent: 102));
      await cubit.change(full.settings.copyWith(fontPercent: 103));
      first.complete(const Right(null));
      await drawing;
      final drawn = verify(
        () => repository.getPicture(any(), captureAny()),
      ).captured.cast<WidgetSettings>();
      expect(drawn.map((settings) => settings.fontPercent), [101, 103]);
    },
  );

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.8125;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: BlocProvider.value(
          value: cubit..load(),
          child: const WidgetEditPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the background colour shows only where it is used', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.text('لون الخلفية'), findsNothing);
    await tester.tap(find.text('لون واحد'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('لون الخلفية'), 100);
    expect(find.text('لون الخلفية'), findsOneWidget);
  });

  test('chosen sunrise and Duha go to the native side and back', () {
    final chosen = full.settings
        .toggleExtraTime(ExtraTime.sunrise)
        .toggleExtraTime(ExtraTime.duha);
    expect(settingsToMap(chosen)['extraTimes'], 'SUNRISE,DUHA');
    expect(settingsFromMap(settingsToMap(chosen)), chosen);
  });

  for (final kind in ['FULL', 'RING', 'PILL', 'LIST']) {
    testWidgets('$kind offers sunrise and Duha, both off', (tester) async {
      final widget = widgetFromMap({
        ..._nativeWidget(4, kind),
        'elements': <Object?>[],
      });
      when(repository.getWidgets).thenAnswer((_) async => Right([widget]));
      await pumpPage(tester);
      await tester.scrollUntilVisible(find.text('الضحى'), 100);
      expect(
        tester
            .widgetList<FilterChip>(find.byType(FilterChip))
            .map((chip) => chip.selected),
        [false, false],
      );
    });
  }

  testWidgets('an ayah offers no font and nothing to hide', (tester) async {
    final ayah = widgetFromMap({
      ..._nativeWidget(3, 'AYAH'),
      'elements': <Object?>[],
    });
    when(repository.getWidgets).thenAnswer((_) async => Right([ayah]));
    await pumpPage(tester);
    expect(find.text('لون الكلام'), findsOneWidget);
    expect(find.text('خط اسم الصلاة'), findsNothing);
    expect(find.text('اللي يظهر'), findsNothing);
    expect(find.text('الشروق'), findsNothing);
  });

  testWidgets('without widgets the page says how to add one', (tester) async {
    when(repository.getWidgets).thenAnswer((_) async => const Right([]));
    await pumpPage(tester);
    expect(find.textContaining('ضغطة طويلة'), findsOneWidget);
  });
}
