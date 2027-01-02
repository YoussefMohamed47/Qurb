import 'dart:io';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/data/mushaf_mapper.dart';
import 'package:qurb/features/quran/data/quran_data_source.dart';
import 'package:qurb/features/quran/data/quran_repository_impl.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/quran_repository.dart';
import 'package:qurb/features/quran/domain/quran_search.dart';
import 'package:qurb/features/quran/domain/quran_use_cases.dart';
import 'package:qurb/features/quran/domain/wird_text.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_state.dart';
import 'package:qurb/features/quran/presentation/cubit/search_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_state.dart';
import 'package:qurb/features/quran/presentation/pages/mushaf_page.dart';
import 'package:qurb/features/quran/presentation/pages/quran_page.dart';
import 'package:qurb/features/quran/presentation/widgets/go_to_page_dialog.dart';
import 'package:qurb/features/quran/presentation/widgets/mushaf_sheet.dart';

class _MockRepository extends Mock implements QuranRepository {}

class _MockTafsirCubit extends MockCubit<TafsirState> implements TafsirCubit {
  @override
  TafsirState get state => const TafsirState();
}

class _MockSource extends Mock implements QuranDataSource {}

/// Three pages with letters in place of the signs of the fonts.
const _small = '''
{"surahs":[{"name":"أ","ayat":3,"meccan":true,"page":1},{"name":"ب","ayat":12,"meccan":false,"page":2}],
"juz":[[1,1,1],[2,2,2]],
"pages":[
[{"surah":1},{"center":true,"ayat":[[1,1,["a","b","c","d","e"]],[1,2,["f"]]]}],
[{"center":false,"ayat":[[1,3,["a"]]]},{"surah":2},{"basmala":true},{"center":false,"ayat":[[2,1,["b"]],[2,2,["c"]]]}],
[{"center":false,"ayat":[[2,3,["a"]]]}]
]}''';

const _mark = (ayah: (surah: 2, ayah: 3), color: BookmarkColor.red);

void main() {
  final mushaf = mushafFromFile(_small);
  late _MockRepository repository;

  setUpAll(() {
    registerFallbackValue((surah: 1, ayah: 1));
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    repository = _MockRepository();
    when(() => repository.getMushaf()).thenAnswer((_) async => Right(mushaf));
    when(
      () => repository.getPlace(),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.savePlace(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(() => repository.isDark()).thenAnswer((_) async => const Right(true));
    when(
      () => repository.setDark(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.loadPageFont(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => repository.getBookmarks(),
    ).thenAnswer((_) async => const Right([_mark]));
  });

  MushafCubit build() => MushafCubit(
    getMushaf: GetMushafUseCase(repository),
    loadPageFont: LoadPageFontUseCase(repository),
    getPlace: GetReadingPlaceUseCase(repository),
    savePlace: SaveReadingPlaceUseCase(repository),
    getDark: GetMushafDarkUseCase(repository),
    setDark: SetMushafDarkUseCase(repository),
    sharePage: SharePageUseCase(repository),
    getWirdText: GetWirdTextUseCase(repository),
  );

  BookmarksCubit bookmarks() => BookmarksCubit(
    getBookmarks: GetBookmarksUseCase(repository),
    saveBookmark: SaveBookmarkUseCase(repository),
    removeBookmark: RemoveBookmarkUseCase(repository),
  );

  group('mushaf', () {
    test('an ayah is found on its page', () {
      expect(mushaf.pageOf((surah: 2, ayah: 2)), 2);
    });

    test('an ayah that does not exist has no page', () {
      expect(mushaf.pageOf((surah: 2, ayah: 99)), isNull);
    });

    test('the juz of a page is the one of its first ayah', () {
      expect(mushaf.juzOf(2).number, 1);
      expect(mushaf.juzOf(3).number, 2);
    });

    test('the basmala is 1:1 without the sign at its end', () {
      expect(mushaf.basmala, ['a', 'b', 'c', 'd']);
    });

    test('a line of an unknown kind is refused', () {
      expect(
        () => mushafFromFile('{"surahs":[],"juz":[],"pages":[[{"x":1}]]}'),
        throwsFormatException,
      );
    });
  });

  group('cubit', () {
    blocTest<MushafCubit, MushafState>(
      'opens the list at the place where the user stopped',
      setUp: () => when(
        () => repository.getPlace(),
      ).thenAnswer((_) async => const Right((surah: 2, ayah: 3))),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(cubit.state.page, 3),
    );

    blocTest<MushafCubit, MushafState>(
      'a place that cannot be read still shows the Mushaf',
      setUp: () => when(
        () => repository.getPlace(),
      ).thenAnswer((_) async => const Left(NativeFailure('quran'))),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.mushaf, mushaf);
        expect(cubit.state.failure, isA<NativeFailure>());
      },
    );

    blocTest<MushafCubit, MushafState>(
      'the light page that the user chose is shown again',
      setUp: () => when(
        () => repository.isDark(),
      ).thenAnswer((_) async => const Right(false)),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(cubit.state.isDark, isFalse),
    );

    blocTest<MushafCubit, MushafState>(
      'choosing the light page saves it',
      build: build,
      seed: () => MushafState(mushaf: mushaf),
      act: (cubit) => cubit.setDark(false),
      verify: (cubit) {
        expect(cubit.state.isDark, isFalse);
        verify(() => repository.setDark(false)).called(1);
      },
    );

    blocTest<MushafCubit, MushafState>(
      'opening a page saves its first ayah',
      build: build,
      seed: () => MushafState(mushaf: mushaf),
      act: (cubit) => cubit.open(3),
      verify: (_) =>
          verify(() => repository.savePlace((surah: 2, ayah: 3))).called(1),
    );

    blocTest<MushafCubit, MushafState>(
      'a page with a basmala needs the font of the first page too',
      build: build,
      seed: () => MushafState(mushaf: mushaf, ready: const {2}),
      verify: (cubit) => expect(cubit.state.isReady(mushaf.page(2)), isFalse),
    );

    blocTest<MushafCubit, MushafState>(
      'opening a page makes the fonts of its neighbours ready',
      build: build,
      seed: () => MushafState(mushaf: mushaf),
      act: (cubit) => cubit.open(2),
      verify: (cubit) => expect(cubit.state.ready, {1, 2, 3}),
    );

    blocTest<MushafCubit, MushafState>(
      'a font that failed can be tried again',
      build: build,
      seed: () => MushafState(mushaf: mushaf, page: 3, broken: const {3}),
      act: (cubit) => cubit.retry(mushaf.page(3)),
      verify: (cubit) {
        expect(cubit.state.isBroken(mushaf.page(3)), isFalse);
        expect(cubit.state.isReady(mushaf.page(3)), isTrue);
      },
    );
  });

  blocTest<MushafCubit, MushafState>(
    'turning the page leaves the found ayah',
    build: build,
    seed: () => MushafState(mushaf: mushaf),
    act: (cubit) async {
      await cubit.open(3, found: (surah: 2, ayah: 3));
      expect(cubit.state.found, (surah: 2, ayah: 3));
      await cubit.open(2);
    },
    verify: (cubit) => expect(cubit.state.found, isNull),
  );

  blocTest<MushafCubit, MushafState>(
    'looking up an ayah keeps the place where the user stopped',
    build: build,
    seed: () => MushafState(mushaf: mushaf, page: 1, lastRead: 1),
    act: (cubit) => cubit.open(3, found: (surah: 2, ayah: 3)),
    verify: (cubit) {
      expect((cubit.state.page, cubit.state.lastRead), (3, 1));
      verifyNever(() => repository.savePlace(any()));
    },
  );

  test('a font that is asked for twice at once is loaded once', () async {
    final source = _MockSource();
    when(() => source.loadPageFont(5)).thenAnswer((_) async {});
    final real = QuranRepositoryImpl(source);
    await (real.loadPageFont(5), real.loadPageFont(5)).wait;
    verify(() => source.loadPageFont(5)).called(1);
  });

  test('a font that failed is loaded again', () async {
    final source = _MockSource();
    when(
      () => source.loadPageFont(5),
    ).thenAnswer((_) async => throw FlutterError('missing'));
    final real = QuranRepositoryImpl(source);
    expect((await real.loadPageFont(5)).isLeft(), isTrue);
    when(() => source.loadPageFont(5)).thenAnswer((_) async {});
    expect((await real.loadPageFont(5)).isRight(), isTrue);
  });

  group('search', () {
    test('two at once read the text once', () async {
      final source = _MockSource();
      when(source.getAyat).thenAnswer(
        (_) async => [
          [1, 1, 'x', true],
        ],
      );
      final real = QuranRepositoryImpl(source);
      await (real.getSearch(), real.getSearch()).wait;
      verify(source.getAyat).called(1);
    });

    blocTest<SearchCubit, SearchState>(
      'only the last of quickly typed words is searched',
      setUp: () => when(
        () => repository.getSearch(),
      ).thenAnswer((_) async => Right(QuranSearch(const []))),
      build: () =>
          SearchCubit(SearchQuranUseCase(repository), pause: Duration.zero),
      act: (cubit) => Future.wait([cubit.search('بب'), cubit.search('ببب')]),
      expect: () => [isA<SearchLoading>(), isA<SearchDone>()],
      verify: (_) => verify(() => repository.getSearch()).called(1),
    );

    blocTest<SearchCubit, SearchState>(
      'one letter is not searched',
      build: () =>
          SearchCubit(SearchQuranUseCase(repository), pause: Duration.zero),
      act: (cubit) => cubit.search('ب'),
      expect: () => [isA<SearchIdle>()],
      verify: (_) => verifyNever(() => repository.getSearch()),
    );
  });

  group('bookmarks', () {
    blocTest<BookmarksCubit, BookmarksState>(
      'a saved one is shown',
      build: bookmarks,
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(cubit.state.colorOf(_mark.ayah), BookmarkColor.red),
    );

    blocTest<BookmarksCubit, BookmarksState>(
      'one that is not saved is not shown, and the others stay',
      setUp: () {
        registerFallbackValue(_mark);
        when(
          () => repository.saveBookmark(any()),
        ).thenAnswer((_) async => const Left(NativeFailure('quran')));
      },
      build: bookmarks,
      act: (cubit) async {
        await cubit.load();
        await cubit.mark((surah: 1, ayah: 1), BookmarkColor.blue);
      },
      verify: (cubit) {
        expect(cubit.state.bookmarks, [_mark]);
        expect(cubit.state.failure, isA<NativeFailure>());
      },
    );

    test('its colour is read from the name that Kotlin uses', () async {
      final source = _MockSource();
      when(source.getBookmarks).thenAnswer(
        (_) async => [
          {'surah': 2, 'ayah': 3, 'color': 'RED'},
        ],
      );
      final result = await QuranRepositoryImpl(source).getBookmarks();
      expect(result.getOrElse(() => []), [_mark]);
    });
  });

  test('a missing file is a content failure', () async {
    final source = _MockSource();
    when(source.readPages).thenThrow(FlutterError('missing'));
    final result = await QuranRepositoryImpl(source).getMushaf();
    expect(
      result.fold((failure) => failure, (_) => null),
      isA<ContentFailure>(),
    );
  });

  Widget app(Widget home, MushafCubit cubit) => MaterialApp(
    theme: appTheme(AppColors.good),
    builder: (_, child) =>
        Directionality(textDirection: TextDirection.rtl, child: child!),
    onGenerateRoute: (_) =>
        MaterialPageRoute<void>(builder: (_) => const SizedBox()),
    home: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: cubit),
        BlocProvider(create: (_) => bookmarks()..load()),
        BlocProvider<TafsirCubit>(create: (_) => _MockTafsirCubit()),
      ],
      child: home,
    ),
  );

  group('pages', () {
    testWidgets('without the files the list says so', (tester) async {
      when(
        () => repository.getMushaf(),
      ).thenAnswer((_) async => const Left(ContentFailure()));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(app(const QuranPage(), cubit));
      expect(find.text('ماقدرناش نقرا ملفات المصحف.'), findsOneWidget);
    });

    testWidgets('a page is not drawn without its font', (tester) async {
      when(
        () => repository.loadPageFont(3),
      ).thenAnswer((_) async => const Left(ContentFailure()));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open(3);
      await tester.pumpWidget(app(const MushafReadingPage(), cubit));
      expect(find.byType(MushafSheet), findsNothing);
      expect(find.text('ماقدرناش نفتح الصفحة دي.'), findsOneWidget);
    });

    testWidgets('a tap on a bookmark opens its page with its ayah', (
      tester,
    ) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(app(const QuranPage(), cubit));
      await tester.tap(find.text('العلامات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ب، آية ٣'));
      await tester.pumpAndSettle();
      expect((cubit.state.page, cubit.state.found), (3, _mark.ayah));
    });

    testWidgets('only the number of a marked ayah has its colour', (
      tester,
    ) async {
      Future<int> coloured(Map<AyahRef, Color> marks) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MushafSheet(
              mushaf: mushaf,
              page: mushaf.page(1),
              colors: MushafColors.dark,
              marks: marks,
            ),
          ),
        );
        return tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(MushafSheet),
                matching: find.byType(DecoratedBox),
              ),
            )
            .where((box) => (box.decoration as BoxDecoration).color != null)
            .length;
      }

      final without = await coloured({});
      final marked = await coloured({(surah: 1, ayah: 1): Colors.red});
      expect(marked - without, 1);
    });

    testWidgets('turning the page opens the next one', (tester) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open(1);
      await tester.pumpWidget(app(const MushafReadingPage(), cubit));
      // The Mushaf opens from the right, so the next page comes from the left.
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      expect(cubit.state.page, 2);
    });

    testWidgets('a tap on the page shows the buttons and another hides them', (
      tester,
    ) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open(1);
      await tester.pumpWidget(app(const MushafReadingPage(), cubit));
      expect(find.byType(BackButton), findsNothing);
      await tester.tap(find.byType(PageView));
      await tester.pump();
      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.byType(PageView));
      await tester.pump();
      expect(find.byType(BackButton), findsNothing);
    });

    Future<void> tapShare(
      WidgetTester tester, {
      String choice = 'الصورة بس',
    }) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open(3);
      await tester.pumpWidget(app(const MushafReadingPage(), cubit));
      await tester.tap(find.byType(PageView));
      await tester.pump();
      await tester.tap(find.byTooltip('مشاركة الصفحة'));
      await tester.pumpAndSettle();
      var isShared = false;
      final shared = untilCalled(
        () => repository.sharePage(any(), any(), text: any(named: 'text')),
      ).then((_) => isShared = true);
      await tester.tap(find.text(choice));
      // Drawing a picture needs real time, and the page goes on with the next frame.
      while (!isShared) {
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      await shared;
      await tester.pump();
    }

    testWidgets('sharing gives a picture of the open page', (tester) async {
      when(
        () => repository.sharePage(any(), any(), text: any(named: 'text')),
      ).thenAnswer((_) async => const Right(unit));
      await tapShare(tester);
      final png =
          verify(() => repository.sharePage(3, captureAny())).captured.single
              as Uint8List;
      // The signature of a PNG file.
      expect(png.take(4), [0x89, 0x50, 0x4E, 0x47]);
      expect(find.text('المشاركة ما فتحتش. جرّب تاني.'), findsNothing);
    });

    testWidgets('the text of the wird goes with the picture', (tester) async {
      when(
        () => repository.isFridayMorning(),
      ).thenAnswer((_) async => const Right(false));
      when(
        () => repository.sharePage(any(), any(), text: any(named: 'text')),
      ).thenAnswer((_) async => const Right(unit));
      await tapShare(tester, choice: 'الصورة مع نص الورد');
      verify(
        () => repository.sharePage(
          3,
          any(),
          text: wirdText(mushaf, mushaf.page(3), withKahf: false),
        ),
      ).called(1);
    });

    testWidgets('a picture that fails says so and keeps the bookmarks', (
      tester,
    ) async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open(3);
      await tester.pumpWidget(
        app(
          MushafReadingPage(takePicture: (_, _) async => throw Exception()),
          cubit,
        ),
      );
      await tester.tap(find.byType(PageView));
      await tester.pump();
      await tester.tap(find.byTooltip('مشاركة الصفحة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الصورة بس'));
      await tester.pumpAndSettle();
      expect(find.text('المشاركة ما فتحتش. جرّب تاني.'), findsOneWidget);
      expect(
        tester.widget<MushafSheet>(find.byType(MushafSheet)).marks,
        contains(_mark.ayah),
      );
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('a page turned meanwhile does not change what is shared', (
      tester,
    ) async {
      when(
        () => repository.sharePage(any(), any(), text: any(named: 'text')),
      ).thenAnswer((_) async => const Right(unit));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open(3);
      await tester.pumpWidget(
        app(
          MushafReadingPage(
            takePicture: (_, _) async {
              await cubit.open(2);
              return Uint8List(0);
            },
          ),
          cubit,
        ),
      );
      await tester.tap(find.byType(PageView));
      await tester.pump();
      await tester.tap(find.byTooltip('مشاركة الصفحة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الصورة بس'));
      await tester.pumpAndSettle();
      verify(() => repository.sharePage(3, any())).called(1);
    });

    testWidgets('a share that does not open says so', (tester) async {
      when(
        () => repository.sharePage(any(), any(), text: any(named: 'text')),
      ).thenAnswer((_) async => const Left(NativeFailure('quran')));
      await tapShare(tester);
      expect(find.text('المشاركة ما فتحتش. جرّب تاني.'), findsOneWidget);
      // The message leaves by itself after a while.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    for (final wrong in ['605', '6666', '-5', '+5', '5.5', '٥٫٥', '0']) {
      testWidgets('"$wrong" cannot be typed as a page', (tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: GoToPageDialog(pageCount: 604)),
        );
        await tester.enterText(find.byType(TextField), '60');
        await tester.enterText(find.byType(TextField), wrong);
        expect(find.text('60'), findsOneWidget);
      });
    }

    for (final last in ['604', '٦٠٤']) {
      testWidgets('"$last" can be typed as a page', (tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: GoToPageDialog(pageCount: 604)),
        );
        await tester.enterText(find.byType(TextField), last);
        expect(find.text(last), findsOneWidget);
      });
    }

    testWidgets('a page number that does not exist is refused', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: GoToPageDialog(pageCount: 604)),
      );
      await tester.enterText(find.byType(TextField), '٦٠٥');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(find.byType(GoToPageDialog), findsOneWidget);
      expect(find.textContaining('اكتب رقم'), findsOneWidget);
    });
  });

  // The files are not in git: see assets/mushaf/README.md.
  final file = File('assets/mushaf/pages.json');
  group(
    'the real file',
    skip: file.existsSync() ? false : 'assets/mushaf/pages.json is missing',
    () {
      late final real = mushafFromFile(file.readAsStringSync());

      test('has every ayah once and in order', () {
        final ayat = <AyahRef>{
          for (final page in real.pages)
            for (final line in page.lines.whereType<AyatLine>())
              for (final part in line.parts) part.ayah,
        };
        expect(ayat.toList(), [
          for (final surah in real.surahs)
            for (var ayah = 1; ayah <= surah.ayatCount; ayah++)
              (surah: surah.number, ayah: ayah),
        ]);
      });

      test('has 604 pages, 114 surahs and 30 parts', () {
        expect(real.pages, hasLength(604));
        expect(real.surahs, hasLength(114));
        expect(real.juz, hasLength(30));
      });

      test('the first ayah of each page leads back to it', () {
        for (final page in real.pages) {
          expect(real.pageOf(page.firstAyah), page.number);
        }
      });
    },
  );
}
