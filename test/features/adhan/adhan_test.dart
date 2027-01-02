import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhan/data/adhan_data_source.dart';
import 'package:qurb/features/adhan/data/adhan_repository_impl.dart';
import 'package:qurb/features/adhan/domain/adhan_repository.dart';
import 'package:qurb/features/adhan/domain/adhan_settings.dart';
import 'package:qurb/features/adhan/domain/adhan_use_cases.dart';
import 'package:qurb/features/adhan/presentation/cubit/adhan_cubit.dart';
import 'package:qurb/features/adhan/presentation/pages/adhan_page.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

class _MockRepository extends Mock implements AdhanRepository {}

class _MockSource extends Mock implements AdhanDataSource {}

/// The same shape as `AdhanChannel.settings()` in Kotlin.
const _native = <Object?, Object?>{
  'off': <Object?>['ASR'],
  'virtueOff': <Object?>['FAJR'],
  'extraOff': <Object?>['SUNRISE'],
  'voice': 'REFAAT',
  'fajrVoice': null,
  'voices': <Object?>[
    <Object?, Object?>{'id': 'REFAAT', 'name': 'محمد رفعت', 'isFajr': false},
    <Object?, Object?>{'id': 'HUSARY', 'name': 'الحصري', 'isFajr': false},
    <Object?, Object?>{'id': 'MAKKAH', 'name': 'الحرم المكي', 'isFajr': true},
  ],
};

void main() {
  final settings = adhanSettingsFromMap(_native);
  late _MockRepository repository;
  late StreamController<void> previewEnded;

  AdhanCubit build() => AdhanCubit(
    getSettings: GetAdhanSettingsUseCase(repository),
    setOff: SetAdhanOffUseCase(repository),
    setVirtueOff: SetVirtueOffUseCase(repository),
    setExtraOff: SetExtraNoticeOffUseCase(repository),
    setVoice: SetVoiceUseCase(repository),
    preview: PreviewVoiceUseCase(repository),
    stopPreview: StopPreviewUseCase(repository),
    watchPreviewEnd: WatchPreviewEndUseCase(repository),
  );

  setUp(() {
    repository = _MockRepository();
    previewEnded = StreamController<void>.broadcast(sync: true);
    addTearDown(previewEnded.close);
    when(() => repository.previewEnded).thenAnswer((_) => previewEnded.stream);
    when(repository.getSettings).thenAnswer((_) async => Right(settings));
    when(
      () => repository.setOff(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.setVirtueOff(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.setExtraOff(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.setVoice(any(), isFajr: any(named: 'isFajr')),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.preview(any()),
    ).thenAnswer((_) async => const Right(true));
    when(repository.stopPreview).thenAnswer((_) async => const Right(unit));
  });

  group('settings from Kotlin', () {
    test('the prayers that are off are read', () {
      expect(settings.off, {Prayer.asr});
    });

    test('the prayers whose hadith is off are read', () {
      expect(settings.virtueOff, {Prayer.fajr});
    });

    test('sunrise and Duha that are off are read', () {
      expect(settings.extraOff, {ExtraTime.sunrise});
    });

    test('no voice means random', () {
      expect(settings.chosen(isFajr: true), isNull);
    });

    test('the Fajr voices are apart from the others', () {
      expect(settings.voicesFor(isFajr: true).map((v) => v.id), ['MAKKAH']);
    });
  });

  test('random is sent to Kotlin as no voice', () async {
    final source = _MockSource();
    when(() => source.call<void>(any(), any())).thenAnswer((_) async {});
    await AdhanRepositoryImpl(source).setVoice(null, isFajr: true);
    verify(
      () => source.call<void>('setVoice', {'isFajr': true, 'voice': null}),
    ).called(1);
  });

  test('a native error becomes a failure', () async {
    final source = _MockSource();
    when(source.getSettings).thenThrow(PlatformException(code: 'adhan'));
    final result = await AdhanRepositoryImpl(source).getSettings();
    expect(
      result.fold((failure) => failure, (_) => null),
      isA<NativeFailure>(),
    );
  });

  group('cubit', () {
    late AdhanCubit cubit;

    setUp(() async {
      cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
    });

    test('switches a prayer off and keeps the others', () async {
      await cubit.toggle(Prayer.isha);
      verify(() => repository.setOff({Prayer.asr, Prayer.isha})).called(1);
    });

    test('switches a prayer on again', () async {
      await cubit.toggle(Prayer.asr);
      verify(() => repository.setOff({})).called(1);
    });

    test('switches the hadith of a prayer off and leaves its adhan', () async {
      await cubit.toggleVirtue(Prayer.asr);
      verify(
        () => repository.setVirtueOff({Prayer.fajr, Prayer.asr}),
      ).called(1);
      verifyNever(() => repository.setOff(any()));
    });

    test('switches the Duha notification off and keeps sunrise off', () async {
      await cubit.toggleExtra(ExtraTime.duha);
      verify(
        () => repository.setExtraOff({ExtraTime.sunrise, ExtraTime.duha}),
      ).called(1);
    });

    test('a second tap on the same voice stops it', () async {
      await cubit.togglePreview('REFAAT');
      await cubit.togglePreview('REFAAT');
      expect(cubit.state.playing, isNull);
      verify(repository.stopPreview).called(1);
    });

    test('a tap on another voice moves to it', () async {
      await cubit.togglePreview('REFAAT');
      await cubit.togglePreview('HUSARY');
      expect(cubit.state.playing, 'HUSARY');
    });

    test('a voice that ends by itself is not shown as playing', () async {
      await cubit.togglePreview('REFAAT');
      previewEnded.add(null);
      expect(cubit.state.playing, isNull);
    });

    test('a voice that cannot play is not shown as playing', () async {
      when(
        () => repository.preview(any()),
      ).thenAnswer((_) async => const Right(false));
      expect(await cubit.togglePreview('REFAAT'), isFalse);
      expect(cubit.state.playing, isNull);
    });
  });

  test('leaving the page stops the voice', () async {
    final cubit = build();
    await cubit.togglePreview('REFAAT');
    await cubit.close();
    verify(repository.stopPreview).called(1);
  });

  group('page', () {
    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(384, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => build()..load(),
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: AdhanPage(),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('shows which prayers and times have a notification', (
      tester,
    ) async {
      await pump(tester);
      expect(
        tester
            .widgetList<SwitchListTile>(find.byType(SwitchListTile))
            .map((tile) => tile.value),
        [
          ...[true, true, false, true, true], // The adhan.
          ...[false, true, true, true, true], // The hadith.
          ...[false, true], // Sunrise and Duha.
        ],
      );
    });

    testWidgets('a tap in the hadith card switches only the hadith', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byType(SwitchListTile).at(5));
      verify(() => repository.setVirtueOff({})).called(1);
      verifyNever(() => repository.setOff(any()));
    });

    testWidgets('a tap on random for the other prayers saves it', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('عشوائي').first);
      verify(() => repository.setVoice(null, isFajr: false)).called(1);
    });

    testWidgets('the play button plays and does not choose', (tester) async {
      await pump(tester);
      await tester.tap(find.byTooltip('اسمع الحصري'));
      await tester.pump();
      expect(find.byTooltip('وقّف الحصري'), findsOneWidget);
      verifyNever(
        () => repository.setVoice(any(), isFajr: any(named: 'isFajr')),
      );
    });

    group('after a choice that was not saved', () {
      final message = find.textContaining('ماقدرناش ننفذ ده');

      Future<void> failToSave(WidgetTester tester) async {
        when(
          () => repository.setVoice(any(), isFajr: any(named: 'isFajr')),
        ).thenAnswer((_) async => Left(NativeFailure('adhan')));
        await pump(tester);
        await tester.tap(find.text('عشوائي').first);
        await tester.pump();
        expect(message, findsOneWidget);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        expect(message, findsNothing);
      }

      testWidgets('playing a voice does not show the error again', (
        tester,
      ) async {
        await failToSave(tester);
        await tester.tap(find.byTooltip('اسمع الحصري'));
        await tester.pump();
        expect(message, findsNothing);
      });

      testWidgets('a second failure shows the error again', (tester) async {
        await failToSave(tester);
        await tester.tap(find.text('عشوائي').first);
        await tester.pump();
        expect(message, findsOneWidget);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      });
    });

    testWidgets('says so when the build has no recordings', (tester) async {
      when(repository.getSettings).thenAnswer(
        (_) async => Right(settings.copyWith(voices: const <Voice>[])),
      );
      await pump(tester);
      expect(find.textContaining('مفيش تسجيلات'), findsNWidgets(2));
    });
  });
}
