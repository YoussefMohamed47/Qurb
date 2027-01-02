import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/di/di.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/routing/routes.dart';
import 'package:qurb/features/adhkar/domain/adhkar_repository.dart';
import 'package:qurb/features/adhkar/domain/adhkar_use_cases.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_request_cubit.dart';
import 'package:qurb/features/hadith/data/hadith_data_source.dart';
import 'package:qurb/features/hadith/data/hadith_repository_impl.dart';
import 'package:qurb/features/hadith/domain/hadith.dart';
import 'package:qurb/features/hadith/domain/hadith_repository.dart';
import 'package:qurb/features/hadith/domain/hadith_use_cases.dart';
import 'package:qurb/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:qurb/features/hadith/presentation/pages/hadith_page.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/cubit/now_bar_cubit.dart';
import 'package:qurb/home_shell.dart';

import '../prayer/now_bar_test.dart' show buildCubit;

/// Without a request, unless a test says otherwise.
class MockHadithRepository extends Mock implements HadithRepository {
  MockHadithRepository() {
    when(() => requests).thenAnswer((_) => const Stream.empty());
    when(takeRequest).thenAnswer((_) async => const Right(null));
  }
}

class _MockAdhkar extends Mock implements AdhkarRepository {}

class _MockNowBar extends Mock implements NowBarRepository {}

HadithCubit buildHadithCubit(HadithRepository repository) => HadithCubit(
  takeRequest: TakeHadithRequestUseCase(repository),
  watchRequests: WatchHadithRequestsUseCase(repository),
  share: ShareHadithUseCase(repository),
);

// Not a real text: no hadith is typed by hand.
Hadith _sample() => Hadith(
  text: 'text',
  attribution: 'attribution',
  grade: 'grade',
  withSource: 'text with source',
);

void main() {
  group('the repository', () {
    const channel = MethodChannel('qurb/hadith');
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('reads the hadith that the native side hands over', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => {
          'text': 'a',
          'attribution': 'b',
          'grade': 'c',
          'withSource': 'd',
        },
      );
      final result = await HadithRepositoryImpl(
        HadithDataSource(),
      ).takeRequest();
      final hadith = result.getOrElse(() => null)!;
      expect(
        [hadith.text, hadith.attribution, hadith.grade, hadith.withSource],
        ['a', 'b', 'c', 'd'],
      );
    });

    test('turns a native error into a failure', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'hadith'),
      );
      final result = await HadithRepositoryImpl(HadithDataSource()).share('a');
      expect(result.isLeft(), isTrue);
    });
  });

  test('what is shared has its source', () async {
    final repository = MockHadithRepository();
    when(
      () => repository.share('text with source'),
    ).thenAnswer((_) async => const Right(unit));
    final cubit = buildHadithCubit(repository);
    addTearDown(cubit.close);
    expect(await cubit.share(_sample()), isTrue);
  });

  testWidgets('the page shows the hadith with its source and grade', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HadithPage(HadithArguments(_sample(), (_) async => true)),
      ),
    );
    expect(find.text('text'), findsOneWidget);
    expect(find.textContaining('attribution', findRichText: true), findsOne);
    expect(find.textContaining('grade', findRichText: true), findsOne);
  });

  testWidgets('a failed share says so', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HadithPage(HadithArguments(_sample(), (_) async => false)),
      ),
    );
    await tester.tap(find.text('مشاركة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('المشاركة ما فتحتش'), findsOneWidget);
    // The message leaves by itself.
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  group('the home screen', () {
    late MockHadithRepository repository;
    late StreamController<void> requests;

    setUp(() {
      repository = MockHadithRepository();
      requests = StreamController<void>.broadcast();
      when(() => repository.requests).thenAnswer((_) => requests.stream);
      final adhkar = _MockAdhkar();
      when(() => adhkar.requests).thenAnswer((_) => const Stream.empty());
      when(adhkar.takeRequest).thenAnswer((_) async => const Right(null));
      getIt
        ..registerFactory(() => buildHadithCubit(repository))
        ..registerFactory(
          () => ReadingRequestCubit(
            takeRequest: TakeReadingRequestUseCase(adhkar),
            watchRequests: WatchReadingRequestsUseCase(adhkar),
            getBook: GetAdhkarBookUseCase(adhkar),
            getProgress: GetAdhkarProgressUseCase(adhkar),
          ),
        );
    });

    tearDown(() async {
      await getIt.reset();
      await requests.close();
    });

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
              Routes.hadith: (context) => HadithPage(
                ModalRoute.of(context)!.settings.arguments! as HadithArguments,
              ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens the hadith that started the app', (tester) async {
      when(repository.takeRequest).thenAnswer((_) async => Right(_sample()));
      await pumpShell(tester);
      expect(find.byType(HadithPage), findsOneWidget);
    });

    testWidgets('opens the hadith while the app is open', (tester) async {
      await pumpShell(tester);
      expect(find.byType(HadithPage), findsNothing);
      when(repository.takeRequest).thenAnswer((_) async => Right(_sample()));
      requests.add(null);
      await tester.pumpAndSettle();
      expect(find.byType(HadithPage), findsOneWidget);
    });
  });
}
