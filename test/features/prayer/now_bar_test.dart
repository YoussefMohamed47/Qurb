import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart' hide State;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/format/arabic_format.dart';
import 'package:qurb/features/prayer/data/now_bar_data_source.dart';
import 'package:qurb/features/prayer/data/now_bar_repository_impl.dart';
import 'package:qurb/features/prayer/data/now_bar_status_mapper.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/domain/now_bar_use_cases.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_state.dart';
import 'package:qurb/features/prayer/presentation/pages/now_bar_status_page.dart';
import 'package:qurb/features/prayer/presentation/pages/prayer_page.dart';
import 'package:qurb/features/prayer/presentation/pages/settings_page.dart';
import 'package:qurb/features/prayer/presentation/widgets/status_view.dart';

class _MockRepository extends Mock implements NowBarRepository {}

class _MockSource extends Mock implements NowBarDataSource {}

/// The same shape as `NowBarChannel.status()` in Kotlin.
Map<Object?, Object?> nativeStatus({
  Map<String, Object?>? state,
  bool location = true,
  bool precise = true,
  bool service = true,
}) => {
  'areaName': 'القاهرة',
  'hasLocation': true,
  'strip': <Object?>[
    <Object?, Object?>{
      'prayer': 'ASR',
      'isJumuah': false,
      'at': 1000,
      'progress': 100,
    },
    <Object?, Object?>{
      'prayer': 'MAGHRIB',
      'isJumuah': false,
      'at': 2000,
      'progress': 40,
    },
  ],
  'extraTimes': <Object?>[],
  'homeExtraTimes': <Object?>[],
  'nowBarExtraTimes': <Object?>[],
  'isHourlyDhikrOn': true,
  'date': <Object?, Object?>{
    'DAY': 'الخميس',
    'GREGORIAN': '٣١ ديسمبر ٢٠٢٦',
    'HIJRI': '٢٢ رجب ١٤٤٨',
  },
  'hiddenDateParts': <Object?>['GREGORIAN'],
  'hijriAdjustment': 0,
  'state': state,
  'method': 'EGYPTIAN',
  'methods': <Object?>['EGYPTIAN', 'KARACHI'],
  'offsets': <Object?, Object?>{'ASR': 2},
  'canPostPromoted': true,
  'isPosted': true,
  'hasPromotable': true,
  'isPromoted': false,
  'notificationsAllowed': true,
  'locationAllowed': location,
  'preciseLocationAllowed': precise,
  'backgroundLocationAllowed': false,
  'locationServiceOn': service,
  'batteryExempt': true,
  'exactAlarmsAllowed': true,
};

NowBarCubit buildCubit(NowBarRepository repository) => NowBarCubit(
  getStatus: GetNowBarStatusUseCase(repository),
  watchChanges: WatchNowBarChangesUseCase(repository),
  showAgain: ShowAgainUseCase(repository),
  setMethod: SetMethodUseCase(repository),
  setOffset: SetOffsetUseCase(repository),
  setHijriAdjustment: SetHijriAdjustmentUseCase(repository),
  setHiddenDateParts: SetHiddenDatePartsUseCase(repository),
  setHomeExtraTimes: SetHomeExtraTimesUseCase(repository),
  setNowBarExtraTimes: SetNowBarExtraTimesUseCase(repository),
  setHourlyDhikr: SetHourlyDhikrUseCase(repository),
  requestAccess: RequestAccessUseCase(repository),
  checkLocation: CheckLocationUseCase(repository),
  openQuranSource: OpenQuranSourceUseCase(repository),
  openPromotionSettings: OpenPromotionSettingsUseCase(repository),
);

void main() {
  group('status mapper', () {
    test('reads the adhan state', () {
      final status = statusFromMap(
        nativeStatus(
          state: {
            'current': 'ASR',
            'next': 'MAGHRIB',
            'isJumuah': false,
            'isNextJumuah': false,
            'nextAt': 2000,
            'changesAt': 1600,
          },
        ),
      );
      expect(status.prayer?.current, Prayer.asr);
      expect(status.prayer?.nextAt, DateTime.fromMillisecondsSinceEpoch(2000));
      expect(status.offsets, {Prayer.asr: 2});
    });

    test('reads the five bars in order', () {
      expect(statusFromMap(nativeStatus()).strip, [
        StripItem(
          prayer: Prayer.asr,
          isJumuah: false,
          at: DateTime.fromMillisecondsSinceEpoch(1000),
          progress: 100,
        ),
        StripItem(
          prayer: Prayer.maghrib,
          isJumuah: false,
          at: DateTime.fromMillisecondsSinceEpoch(2000),
          progress: 40,
        ),
      ]);
    });

    test('shows only the parts of the date that are not hidden', () {
      expect(statusFromMap(nativeStatus()).shownDate, [
        'الخميس',
        '٢٢ رجب ١٤٤٨',
      ]);
    });

    test('reads the chosen sunrise with its bar', () {
      final status = statusFromMap({
        ...nativeStatus(),
        'extraTimes': <Object?>[
          <Object?, Object?>{'extra': 'SUNRISE', 'at': 300, 'progress': 40},
        ],
        'homeExtraTimes': <Object?>['SUNRISE'],
      });
      expect(status.homeExtraTimes, {ExtraTime.sunrise});
      expect(status.extraTimes, [
        ExtraItem(
          extra: ExtraTime.sunrise,
          at: DateTime.fromMillisecondsSinceEpoch(300),
          progress: 40,
        ),
      ]);
    });

    test('has no prayer while the location is unknown', () {
      expect(statusFromMap(nativeStatus()).prayer, isNull);
    });

    test('asks for background location only after location is allowed', () {
      expect(statusFromMap(nativeStatus()).missingAccess, [
        Access.backgroundLocation,
      ]);
      expect(statusFromMap(nativeStatus(location: false)).missingAccess, [
        Access.location,
      ]);
    });

    test(
      'asks for the precise location when only the approximate is allowed',
      () {
        expect(
          statusFromMap(nativeStatus(precise: false)).missingAccess,
          contains(Access.preciseLocation),
        );
      },
    );
  });

  test('the reason for a missing notification follows what blocks it', () {
    final shown = statusFromMap(nativeStatus());
    final hidden = shown.copyWith(isPosted: false);
    expect(shown.notPostedReason, isNull);
    expect(hidden.notPostedReason, NotPostedReason.dismissed);
    final noPlace = hidden.copyWith(hasLocation: false);
    expect(noPlace.notPostedReason, NotPostedReason.noLocation);
    expect(
      noPlace.copyWith(access: {}).notPostedReason,
      NotPostedReason.notificationsOff,
    );
  });

  group('repository', () {
    test('turns a native error into a failure', () async {
      final source = _MockSource();
      when(source.getStatus).thenThrow(PlatformException(code: 'now_bar'));
      final result = await NowBarRepositoryImpl(source).getStatus();
      expect(result.fold((f) => f, (_) => null), isA<NativeFailure>());
    });

    test('no answer about the place is a failure, not "not found"', () async {
      final source = _MockSource();
      when(
        () => source.call<String>('checkLocation'),
      ).thenAnswer((_) async => null);
      final result = await NowBarRepositoryImpl(source).checkLocation();
      expect(result.isLeft(), isTrue);
    });

    test('reads how the search for the place ended', () async {
      final source = _MockSource();
      when(
        () => source.call<String>('checkLocation'),
      ).thenAnswer((_) async => 'UNCHANGED');
      final result = await NowBarRepositoryImpl(source).checkLocation();
      expect(
        result,
        const Right<Failure, LocationCheck>(LocationCheck.unchanged),
      );
    });
  });

  group('cubit', () {
    late _MockRepository repository;
    late StreamController<void> changes;
    final status = statusFromMap(nativeStatus());

    setUp(() {
      repository = _MockRepository();
      changes = StreamController<void>();
      when(() => repository.changes).thenAnswer((_) => changes.stream);
      when(repository.getStatus).thenAnswer((_) async => Right(status));
    });

    NowBarCubit build() => buildCubit(repository);

    blocTest<NowBarCubit, NowBarState>(
      'reloads when the native side changes',
      build: build,
      act: (_) => changes.add(null),
      expect: () => [NowBarState(status: status)],
    );

    test('showing a hidden part of the date keeps the others', () async {
      when(
        () => repository.setHiddenDateParts(const {}),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.toggleDatePart(DatePart.gregorian);
      verify(() => repository.setHiddenDateParts(const {})).called(1);
    });

    test('a choice for the Now Bar does not change the home screen', () async {
      const chosen = {ExtraTime.sunrise};
      when(
        () => repository.setNowBarExtraTimes(chosen),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.toggleNowBarExtraTime(ExtraTime.sunrise);
      verify(() => repository.setNowBarExtraTimes(chosen)).called(1);
      verifyNever(() => repository.setHomeExtraTimes(chosen));
    });

    test('choosing Duha keeps sunrise', () async {
      const both = {ExtraTime.sunrise, ExtraTime.duha};
      when(repository.getStatus).thenAnswer(
        (_) async =>
            Right(status.copyWith(homeExtraTimes: {ExtraTime.sunrise})),
      );
      when(
        () => repository.setHomeExtraTimes(both),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.toggleHomeExtraTime(ExtraTime.duha);
      verify(() => repository.setHomeExtraTimes(both)).called(1);
    });

    blocTest<NowBarCubit, NowBarState>(
      'keeps the last status when a command fails',
      build: () {
        when(
          repository.showAgain,
        ).thenAnswer((_) async => const Left(NativeFailure('x')));
        return build();
      },
      seed: () => NowBarState(status: status),
      act: (cubit) => cubit.showAgain(),
      expect: () => [
        isA<NowBarState>()
            .having((s) => s.status, 'status', status)
            .having((s) => s.failure, 'failure', isNotNull),
      ],
    );
  });

  group('locate button', () {
    late _MockRepository repository;

    setUp(() {
      repository = _MockRepository();
      when(() => repository.changes).thenAnswer((_) => const Stream.empty());
      when(
        () => repository.requestAccess(Access.location),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => repository.requestAccess(Access.locationService),
      ).thenAnswer((_) async => const Right(unit));
      when(
        repository.checkLocation,
      ).thenAnswer((_) async => const Right(LocationCheck.updated));
    });

    Future<LocateResult> locateWith(NowBarStatus status) async {
      when(repository.getStatus).thenAnswer((_) async => Right(status));
      final cubit = buildCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      return cubit.locate();
    }

    test('asks for the permission when it is missing', () async {
      final started = await locateWith(
        statusFromMap(nativeStatus(location: false)),
      );
      expect(started, LocateResult.asked);
      verify(() => repository.requestAccess(Access.location)).called(1);
      verifyNever(repository.checkLocation);
    });

    test('opens the location setting when the service is off', () async {
      await locateWith(statusFromMap(nativeStatus(service: false)));
      verify(() => repository.requestAccess(Access.locationService)).called(1);
      verifyNever(repository.checkLocation);
    });

    test('looks for the place when nothing blocks it', () async {
      expect(
        await locateWith(statusFromMap(nativeStatus())),
        LocateResult.updated,
      );
    });

    test('does not say "updated" when nothing changed', () async {
      when(
        repository.checkLocation,
      ).thenAnswer((_) async => const Right(LocationCheck.unchanged));
      expect(
        await locateWith(statusFromMap(nativeStatus())),
        LocateResult.unchanged,
      );
    });

    test('says so when the phone finds no place', () async {
      when(
        repository.checkLocation,
      ).thenAnswer((_) async => const Right(LocationCheck.missing));
      expect(
        await locateWith(statusFromMap(nativeStatus())),
        LocateResult.notFound,
      );
    });

    test('does not blame the phone when the native side fails', () async {
      when(
        repository.checkLocation,
      ).thenAnswer((_) async => const Left(NativeFailure('no_answer')));
      expect(
        await locateWith(statusFromMap(nativeStatus())),
        LocateResult.failed,
      );
    });
  });

  testWidgets('tapping a failed check looks for the missing place', (
    tester,
  ) async {
    final repository = _MockRepository();
    when(() => repository.changes).thenAnswer((_) => const Stream.empty());
    when(repository.getStatus).thenAnswer(
      (_) async => Right(
        statusFromMap(
          nativeStatus(),
        ).copyWith(isPosted: false, hasLocation: false),
      ),
    );
    when(
      repository.checkLocation,
    ).thenAnswer((_) async => const Right(LocationCheck.updated));
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => buildCubit(repository)..load(),
        child: const MaterialApp(home: NowBarStatusPage()),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('الإشعار متبعت'));
    await tester.pump();
    verify(repository.checkLocation).called(1);
  });

  testWidgets('tapping the check of a dismissed notification shows it again', (
    tester,
  ) async {
    final repository = _MockRepository();
    when(() => repository.changes).thenAnswer((_) => const Stream.empty());
    when(repository.getStatus).thenAnswer(
      (_) async =>
          Right(statusFromMap(nativeStatus()).copyWith(isPosted: false)),
    );
    when(repository.showAgain).thenAnswer((_) async => const Right(unit));
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => buildCubit(repository)..load(),
        child: const MaterialApp(home: NowBarStatusPage()),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('الإشعار متبعت'));
    await tester.pump();
    verify(repository.showAgain).called(1);
  });

  group('after a command that failed', () {
    final message = find.textContaining('ماقدرناش ننفذ ده');

    Future<NowBarCubit> failOnce(WidgetTester tester) async {
      final repository = _MockRepository();
      when(() => repository.changes).thenAnswer((_) => const Stream.empty());
      when(
        repository.getStatus,
      ).thenAnswer((_) async => Right(statusFromMap(nativeStatus())));
      when(
        repository.showAgain,
      ).thenAnswer((_) async => Left(NativeFailure('now_bar')));
      // Still looking for the place.
      when(
        repository.checkLocation,
      ).thenAnswer((_) => Completer<Either<Failure, LocationCheck>>().future);
      final cubit = buildCubit(repository);
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            home: StatusView(builder: (_, _) => const SizedBox()),
          ),
        ),
      );
      await cubit.showAgain();
      await tester.pump();
      expect(message, findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(message, findsNothing);
      return cubit;
    }

    testWidgets('looking for the place does not show the error again', (
      tester,
    ) async {
      final cubit = await failOnce(tester);
      unawaited(cubit.locate());
      await tester.pump();
      await tester.pump();
      expect(message, findsNothing);
    });

    testWidgets('a second failure shows the error again', (tester) async {
      final cubit = await failOnce(tester);
      await cubit.showAgain();
      await tester.pump();
      expect(message, findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('the settings start with sunrise and Duha off', (tester) async {
    tester.view
      ..physicalSize = const Size(384, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _MockRepository();
    when(() => repository.changes).thenAnswer((_) => const Stream.empty());
    when(
      repository.getStatus,
    ).thenAnswer((_) async => Right(statusFromMap(nativeStatus())));
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => buildCubit(repository)..load(),
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.pump();
    expect(
      tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .map((tile) => tile.value),
      [false, false, false, false],
    );
  });

  testWidgets('the hourly dhikr can be switched off', (tester) async {
    tester.view
      ..physicalSize = const Size(384, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _MockRepository();
    when(() => repository.changes).thenAnswer((_) => const Stream.empty());
    when(
      repository.getStatus,
    ).thenAnswer((_) async => Right(statusFromMap(nativeStatus())));
    when(
      () => repository.setHourlyDhikr(isOn: any(named: 'isOn')),
    ).thenAnswer((_) async => const Right(unit));
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => buildCubit(repository)..load(),
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('ذكر كل ساعة'));
    verify(() => repository.setHourlyDhikr(isOn: false)).called(1);
  });

  group('the navigation bar does not cover the end of', () {
    const barHeight = 48.0;
    for (final page in const <Widget>[
      PrayerPage(),
      SettingsPage(),
      NowBarStatusPage(),
    ]) {
      testWidgets('${page.runtimeType}', (tester) async {
        tester.view
          ..physicalSize = const Size(384, 500)
          ..devicePixelRatio = 1
          ..padding = const FakeViewPadding(bottom: barHeight);
        addTearDown(tester.view.reset);
        final repository = _MockRepository();
        when(() => repository.changes).thenAnswer((_) => const Stream.empty());
        when(
          repository.getStatus,
        ).thenAnswer((_) async => Right(statusFromMap(nativeStatus())));
        await tester.pumpWidget(
          BlocProvider(
            create: (_) => buildCubit(repository)..load(),
            child: MaterialApp(home: page),
          ),
        );
        await tester.pump();
        final list = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        // A lazy list learns its full length only while it scrolls.
        for (var i = 0; i < 5; i++) {
          list.position.jumpTo(list.position.maxScrollExtent);
          await tester.pump();
        }
        final lastItem = tester.getRect(
          find.byType(page is NowBarStatusPage ? OutlinedButton : Card).last,
        );
        expect(lastItem.bottom, lessThanOrEqualTo(500 - barHeight));
      });
    }
  });

  group('Arabic format', () {
    test('clock uses 12 hours', () {
      expect(formatClock(DateTime(2026, 1, 1, 0, 5)), '١٢:٠٥ ص');
      expect(formatClock(DateTime(2026, 1, 1, 14, 48)), '٢:٤٨ م');
    });

    test('countdown never goes below zero', () {
      expect(
        formatCountdown(const Duration(minutes: 42, seconds: 10)),
        '٠:٤٢:١٠',
      );
      expect(formatCountdown(const Duration(seconds: -5)), '٠:٠٠:٠٠');
    });
  });
}
