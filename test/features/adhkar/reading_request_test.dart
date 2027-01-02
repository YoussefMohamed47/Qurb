import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/di/di.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/domain/adhkar_repository.dart';
import 'package:qurb/features/adhkar/domain/adhkar_use_cases.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_cubit.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_request_cubit.dart';
import 'package:qurb/features/adhkar/presentation/pages/adhkar_page.dart';
import 'package:qurb/features/adhkar/presentation/pages/reading_page.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/home_shell.dart';

import '../prayer/now_bar_test.dart' show buildCubit;
import '../hadith/hadith_test.dart' show MockHadithRepository, buildHadithCubit;
import 'adhkar_files.dart';

class _MockRepository extends Mock implements AdhkarRepository {}

class _MockNowBar extends Mock implements NowBarRepository {}

void main() {
  final book = readBook();
  late _MockRepository repository;
  late StreamController<void> requests;

  /// The answers of the native side, in order. Then there is no request.
  void answer(List<String> keys) {
    final left = [...keys];
    when(
      repository.takeRequest,
    ).thenAnswer((_) async => Right(left.isEmpty ? null : left.removeAt(0)));
  }

  setUp(() {
    repository = _MockRepository();
    requests = StreamController<void>.broadcast();
    when(() => repository.requests).thenAnswer((_) => requests.stream);
    when(repository.getBook).thenAnswer((_) async => Right(book));
    when(repository.getProgress).thenAnswer((_) async => const Right({}));
  });

  tearDown(() => requests.close());

  ReadingRequestCubit build() => ReadingRequestCubit(
    takeRequest: TakeReadingRequestUseCase(repository),
    watchRequests: WatchReadingRequestsUseCase(repository),
    getBook: GetAdhkarBookUseCase(repository),
    getProgress: GetAdhkarProgressUseCase(repository),
  );

  Future<ReadingRequest?> check() async {
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.check();
    return cubit.state;
  }

  void finished(Occasion occasion) {
    final chapter = book.chapter(occasion.chapterId);
    when(repository.getProgress).thenAnswer(
      (_) async => Right({
        occasion.name: {
          for (final dhikr in chapter.adhkar) dhikr.id: dhikr.count,
        },
      }),
    );
  }

  test('the app opens as usual without a request', () async {
    answer([]);
    expect(await check(), isNull);
  });

  test('the evening opens as the evening, not as the morning', () async {
    answer(['evening']);
    final request = await check();
    expect(request?.reading?.occasion, Occasion.evening);
  });

  test('a number opens its chapter', () async {
    answer(['96']);
    final request = await check();
    expect(request?.reading?.chapter.id, 96);
  });

  test('a chapter that is not open does not open', () async {
    answer(['13']);
    final request = await check();
    expect(request, isNotNull);
    expect(request?.reading, isNull);
  });

  test('a book that cannot be read opens no chapter', () async {
    answer(['evening']);
    when(
      repository.getBook,
    ).thenAnswer((_) async => const Left(ContentFailure()));
    expect((await check())?.reading, isNull);
  });

  test('finished after-prayer adhkar start again', () async {
    answer(['afterPrayer']);
    finished(Occasion.afterPrayer);
    expect((await check())?.done, isEmpty);
  });

  test('a finished evening stays finished', () async {
    answer(['evening']);
    finished(Occasion.evening);
    final request = await check();
    expect(request!.reading!.isFinished(request.done), isTrue);
  });

  group('the home screen', () {
    setUp(() {
      getIt
        ..registerFactory(build)
        ..registerFactory(() => buildHadithCubit(MockHadithRepository()))
        ..registerFactory(
          () => AdhkarCubit(
            getBook: GetAdhkarBookUseCase(repository),
            getProgress: GetAdhkarProgressUseCase(repository),
          ),
        );
    });

    tearDown(getIt.reset);

    Future<void> pumpShell(WidgetTester tester) async {
      final nowBar = _MockNowBar();
      when(() => nowBar.changes).thenAnswer((_) => const Stream.empty());
      when(
        nowBar.getStatus,
      ).thenAnswer((_) async => const Left(NativeFailure('x')));
      await tester.pumpWidget(
        BlocProvider<NowBarCubit>(
          create: (_) => buildCubit(nowBar)..load(),
          child: MaterialApp(
            home: const HomeShell(prayer: Prayer.isha),
            routes: {
              Routes.reading: (context) {
                final arguments =
                    ModalRoute.of(context)!.settings.arguments!
                        as ReadingArguments;
                return Scaffold(
                  appBar: AppBar(),
                  body: Text('opened ${arguments.reading.key}'),
                );
              },
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens the chapter that started the app', (tester) async {
      answer(['morning']);
      await pumpShell(tester);
      expect(find.text('opened morning'), findsOneWidget);
    });

    testWidgets('goes back to the list of the chapters', (tester) async {
      answer(['morning']);
      await pumpShell(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AdhkarPage), findsOneWidget);
    });

    testWidgets('a new request takes the place of an open chapter', (
      tester,
    ) async {
      answer(['morning', 'evening']);
      await pumpShell(tester);
      requests.add(null);
      await tester.pumpAndSettle();
      expect(find.text('opened evening'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AdhkarPage), findsOneWidget);
    });
  });
}
