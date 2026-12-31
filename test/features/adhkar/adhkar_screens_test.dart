import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/adhkar/data/adhkar_data_source.dart';
import 'package:qurb/features/adhkar/data/adhkar_repository_impl.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/domain/adhkar_repository.dart';
import 'package:qurb/features/adhkar/domain/adhkar_use_cases.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_cubit.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_state.dart';
import 'package:qurb/features/adhkar/presentation/pages/adhkar_page.dart';
import 'package:qurb/features/adhkar/presentation/pages/reading_page.dart';

import 'adhkar_files.dart';

class _MockRepository extends Mock implements AdhkarRepository {}

class _MockSource extends Mock implements AdhkarDataSource {}

void main() {
  final book = readBook();
  final evening = Reading(
    chapter: book.chapter(27),
    occasion: Occasion.evening,
  );
  // 75 is said once, 76 three times.
  final all = {
    for (final dhikr in evening.chapter.adhkar) dhikr.id: dhikr.count,
  };
  late _MockRepository repository;

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.saveProgress(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
  });

  ReadingCubit buildReading(Map<int, int> done) => ReadingCubit(
    saveProgress: SaveAdhkarProgressUseCase(repository),
    reading: evening,
    done: done,
  );

  group('counter', () {
    test('opens at the first dhikr that is not finished', () {
      expect(buildReading({75: 1, 76: 2}).state.dhikr.id, 76);
    });

    blocTest<ReadingCubit, ReadingState>(
      'a count is saved under its own time of day',
      build: () => buildReading({75: 1}),
      act: (cubit) => cubit.count(),
      verify: (cubit) {
        expect(cubit.state.remaining, 2);
        verify(
          () => repository.saveProgress('evening', {75: 1, 76: 1}),
        ).called(1);
      },
    );

    blocTest<ReadingCubit, ReadingState>(
      'moves on when the dhikr is finished',
      build: () => buildReading({75: 1, 76: 2}),
      act: (cubit) => cubit.count(),
      verify: (cubit) => expect(cubit.state.dhikr.id, 77),
    );

    blocTest<ReadingCubit, ReadingState>(
      'stops at zero',
      build: () => buildReading({75: 1}),
      act: (cubit) async {
        cubit.previous();
        await cubit.count();
      },
      verify: (cubit) {
        expect(cubit.state.done, {75: 1});
        verifyNever(() => repository.saveProgress(any(), any()));
      },
    );

    blocTest<ReadingCubit, ReadingState>(
      'goes back to a skipped dhikr before the chapter is finished',
      build: () => buildReading({...all, 75: 0, 98: all[98]! - 1}),
      act: (cubit) async {
        while (cubit.state.dhikr.id != 98) {
          cubit.next();
        }
        await cubit.count();
      },
      verify: (cubit) {
        expect(cubit.state.isFinished, isFalse);
        expect(cubit.state.dhikr.id, 75);
      },
    );

    blocTest<ReadingCubit, ReadingState>(
      'starts the chapter again',
      build: () => buildReading(all),
      act: (cubit) => cubit.restart(),
      verify: (cubit) {
        expect(cubit.state.dhikr.id, 75);
        expect(cubit.state.done, isEmpty);
        verify(() => repository.saveProgress('evening', {})).called(1);
      },
    );

    blocTest<ReadingCubit, ReadingState>(
      'keeps counting when the phone does not save',
      setUp: () => when(
        () => repository.saveProgress(any(), any()),
      ).thenAnswer((_) async => const Left(NativeFailure('x'))),
      build: () => buildReading({75: 1}),
      act: (cubit) => cubit.count(),
      verify: (cubit) {
        expect(cubit.state.remaining, 2);
        expect(cubit.state.isNotSaved, isTrue);
      },
    );
  });

  group('repository', () {
    test('a file that cannot be read is a failure', () async {
      final source = _MockSource();
      when(source.readBook).thenAnswer((_) async => '{}');
      when(source.readReviewed).thenAnswer((_) async => '[]');
      when(source.readQuran).thenAnswer((_) async => '');
      final result = await AdhkarRepositoryImpl(source).getBook();
      expect(
        result.fold((failure) => failure, (_) => null),
        isA<ContentFailure>(),
      );
    });

    test('reads the progress that Kotlin sends', () async {
      final source = _MockSource();
      when(source.getProgress).thenAnswer(
        (_) async => <Object?, Object?>{
          'evening': <Object?, Object?>{75: 1},
        },
      );
      final result = await AdhkarRepositoryImpl(source).getProgress();
      expect(result.getOrElse(() => {}), {
        'evening': {75: 1},
      });
    });

    test('a missing channel is a failure', () async {
      final source = _MockSource();
      when(source.getProgress).thenThrow(MissingPluginException());
      final result = await AdhkarRepositoryImpl(source).getProgress();
      expect(result.isLeft(), isTrue);
    });
  });

  group('screens', () {
    Widget app(Widget home) => MaterialApp(
      theme: appTheme(AppColors.bad),
      builder: (_, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: home,
    );

    void usePhone(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(384, 832)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> pumpList(
      WidgetTester tester, {
      required Either<Failure, AdhkarBook> result,
      TodayProgress progress = const {},
    }) async {
      usePhone(tester);
      when(repository.getBook).thenAnswer((_) async => result);
      when(repository.getProgress).thenAnswer((_) async => Right(progress));
      await tester.pumpWidget(
        app(
          BlocProvider(
            create: (_) => AdhkarCubit(
              getBook: GetAdhkarBookUseCase(repository),
              getProgress: GetAdhkarProgressUseCase(repository),
            )..load(),
            child: const AdhkarPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> pumpReading(WidgetTester tester, Map<int, int> done) async {
      usePhone(tester);
      await tester.pumpWidget(
        app(
          BlocProvider(
            create: (_) => buildReading(done),
            child: const ReadingPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('chapters that are not reviewed are closed', (tester) async {
      await pumpList(tester, result: Right(readBook(reviewed: '[]')));
      expect(find.text('تحت المراجعة'), findsNWidgets(5));
      expect(find.text('باقي حصن المسلم'), findsNothing);
    });

    testWidgets('a finished evening leaves the morning open', (tester) async {
      await pumpList(tester, result: Right(book), progress: {'evening': all});
      expect(find.text('خلصت النهارده'), findsOneWidget);
      expect(find.text('بعد الفجر'), findsOneWidget);
    });

    testWidgets('a file that cannot be read offers another try', (
      tester,
    ) async {
      await pumpList(tester, result: const Left(ContentFailure()));
      expect(find.text('حاول تاني'), findsOneWidget);
    });

    testWidgets('says that the progress cannot be read', (tester) async {
      usePhone(tester);
      when(repository.getBook).thenAnswer((_) async => Right(book));
      when(
        repository.getProgress,
      ).thenAnswer((_) async => const Left(NativeFailure('x')));
      await tester.pumpWidget(
        app(
          BlocProvider(
            create: (_) => AdhkarCubit(
              getBook: GetAdhkarBookUseCase(repository),
              getProgress: GetAdhkarProgressUseCase(repository),
            )..load(),
            child: const AdhkarPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ماقدرناش نقرا اللي خلصته النهارده.'), findsOneWidget);
      expect(find.text('الصباح'), findsOneWidget);
    });

    testWidgets('says once that the counter is not saved', (tester) async {
      when(
        () => repository.saveProgress(any(), any()),
      ).thenAnswer((_) async => const Left(NativeFailure('x')));
      await pumpReading(tester, {75: 1});
      await tester.tapAt(tester.getCenter(find.byType(Card)));
      await tester.pumpAndSettle();
      final message = find.textContaining('مش هيتحفظ');
      expect(message, findsOneWidget);
      expect(
        tester.getRect(message).bottom,
        lessThan(tester.getRect(find.byType(CircularProgressIndicator)).top),
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(message, findsNothing);
    });

    testWidgets('a tap on the card counts', (tester) async {
      await pumpReading(tester, {75: 1});
      await tester.tapAt(tester.getCenter(find.byType(Card)));
      await tester.pumpAndSettle();
      expect(find.text('باقي من ٣'), findsOneWidget);
      expect(find.text('٢'), findsOneWidget);
    });

    testWidgets('a finished chapter can start again', (tester) async {
      await pumpReading(tester, all);
      expect(find.text('خلصت الباب'), findsOneWidget);
      await tester.tap(find.text('من الأول'));
      await tester.pumpAndSettle();
      expect(find.text('١ من ٢٤'), findsOneWidget);
    });

    testWidgets('large text still fits', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpReading(tester, {});
      expect(tester.takeException(), isNull);
    });
  });
}
