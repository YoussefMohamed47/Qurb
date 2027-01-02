import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/data/mushaf_mapper.dart';
import 'package:qurb/features/quran/data/tafsir_mapper.dart';
import 'package:qurb/features/quran/domain/quran_repository.dart';
import 'package:qurb/features/quran/domain/quran_use_cases.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';
import 'package:qurb/features/quran/domain/tafsir_repository.dart';
import 'package:qurb/features/quran/domain/tafsir_use_cases.dart';
import 'package:qurb/features/quran/presentation/cubit/bookmarks_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_cubit.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_cubit.dart';
import 'package:qurb/features/quran/presentation/pages/mushaf_page.dart';
import 'package:qurb/features/quran/presentation/widgets/mushaf_sheet.dart';

class _MockRepository extends Mock implements QuranRepository {}

class _MockTafsirs extends Mock implements TafsirRepository {}

// Letters in place of the signs of the fonts and of the text of the tafsir.
const _mushaf = '''
{"surahs":[{"name":"أ","ayat":4,"meccan":true,"page":1}],"juz":[[1,1,1]],
"pages":[
[{"center":false,"ayat":[[1,1,["a","b"]],[1,2,["c"]]]},{"center":false,"ayat":[[1,2,["d"]],[1,3,["e"]]]}],
[{"center":false,"ayat":[[1,4,["a"]]]}]
]}''';
const _tafsir =
    '{"entries":[[1,1,1,["one"]],[1,2,3,["two ","quote"," three"]],[1,4,4,["four"]]]}';

void main() {
  final mushaf = mushafFromFile(_mushaf);
  final tafsir = muyassarFromFile(_tafsir).single;

  group('tafsir', () {
    test('every second part of al-Muyassar is a quote from the Quran', () {
      expect(tafsir.texts[1].body, [
        (text: 'two ', style: TafsirStyle.plain),
        (text: 'quote', style: TafsirStyle.quranFont),
        (text: ' three', style: TafsirStyle.plain),
      ]);
    });

    test('a text for several ayat is found from each of them', () {
      for (final ayah in [2, 3]) {
        expect(tafsir.readingsOf([ayah]).single.text, tafsir.texts[1]);
      }
    });

    test('some ayat have each of their texts once, with its ayat', () {
      final readings = tafsir.readingsOf([1, 2, 3]);
      expect(readings.map((reading) => reading.ayat.map((a) => a.ayah)), [
        [1],
        [2, 3],
      ]);
    });

    test('the words of an ayah come from all its lines', () {
      expect(mushaf.page(1).wordsOf((surah: 1, ayah: 2)), ['c', 'd']);
    });

    test('the plain text has its title, the real brackets and its source', () {
      final text = tafsirAsText(TafsirBook.muyassar, [
        (
          ayat: const [],
          text: const TafsirText(
            body: [(text: '\u{FD61}x\u{FD60}', style: TafsirStyle.quranFont)],
            notes: [(text: 'note', style: TafsirStyle.plain)],
          ),
        ),
      ], title: 'title');
      expect(
        text,
        'title\n\n\u{FD3F}x\u{FD3E}\nnote\n\n'
        'المصدر: ${TafsirBook.muyassar.source}',
      );
    });
  });

  group('sheet', () {
    late _MockRepository repository;
    late _MockTafsirs tafsirs;
    late TafsirCubit tafsirCubit;

    setUpAll(() {
      registerFallbackValue((surah: 1, ayah: 1));
      registerFallbackValue(<AyahRef>{});
      registerFallbackValue(TafsirBook.muyassar);
      registerFallbackValue((
        ayah: (surah: 1, ayah: 1),
        color: BookmarkColor.red,
      ));
    });

    setUp(() {
      repository = _MockRepository();
      when(() => repository.getMushaf()).thenAnswer((_) async => Right(mushaf));
      when(
        () => repository.getBookmarks(),
      ).thenAnswer((_) async => const Right([]));
      tafsirs = _MockTafsirs();
      when(() => tafsirs.getReadings(any(), any())).thenAnswer((call) async {
        final ayat = call.positionalArguments[1] as Set<AyahRef>;
        return Right(tafsir.readingsOf(ayat.map((ayah) => ayah.ayah)));
      });
      when(
        () => tafsirs.getInstalled(),
      ).thenAnswer((_) async => const Right({TafsirBook.muyassar}));
      when(
        () => tafsirs.getChosen(),
      ).thenAnswer((_) async => const Right(TafsirBook.muyassar));
      when(
        () => tafsirs.setChosen(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => tafsirs.share(any()),
      ).thenAnswer((_) async => const Right(unit));
      tafsirCubit = TafsirCubit(
        getReadings: GetTafsirUseCase(tafsirs),
        getInstalled: GetInstalledTafsirsUseCase(tafsirs),
        download: DownloadTafsirUseCase(tafsirs),
        getChosen: GetChosenTafsirUseCase(tafsirs),
        setChosen: SetChosenTafsirUseCase(tafsirs),
        share: ShareTafsirUseCase(tafsirs),
      );
      addTearDown(tafsirCubit.close);
      when(
        () => repository.getPlace(),
      ).thenAnswer((_) async => const Right(null));
      when(
        () => repository.isDark(),
      ).thenAnswer((_) async => const Right(true));
      when(
        () => repository.savePlace(any()),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => repository.loadPageFont(any()),
      ).thenAnswer((_) async => const Right(unit));
    });

    Future<void> open(WidgetTester tester) async {
      final cubit = MushafCubit(
        getMushaf: GetMushafUseCase(repository),
        loadPageFont: LoadPageFontUseCase(repository),
        getPlace: GetReadingPlaceUseCase(repository),
        savePlace: SaveReadingPlaceUseCase(repository),
        getDark: GetMushafDarkUseCase(repository),
        setDark: SetMushafDarkUseCase(repository),
        sharePage: SharePageUseCase(repository),
        getWirdText: GetWirdTextUseCase(repository),
      );
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.open(1);
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(AppColors.good),
          builder: (_, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: cubit),
              BlocProvider.value(value: tafsirCubit),
              BlocProvider(
                create: (_) => BookmarksCubit(
                  getBookmarks: GetBookmarksUseCase(repository),
                  saveBookmark: SaveBookmarkUseCase(repository),
                  removeBookmark: RemoveBookmarkUseCase(repository),
                )..load(),
              ),
            ],
            child: const MushafReadingPage(),
          ),
        ),
      );
    }

    testWidgets('a long press on a word opens the tafsir of its ayah', (
      tester,
    ) async {
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      expect(find.textContaining('quote', findRichText: true), findsOneWidget);
      expect(find.text('one', findRichText: true), findsNothing);
      expect(find.textContaining('المصدر'), findsOneWidget);
    });

    testWidgets(
      'the chosen ayah keeps another colour until the tafsir closes',
      (tester) async {
        Color? colorOf(String word) => tester
            .widget<MushafWord>(
              find
                  .descendant(
                    of: find.byType(MushafSheet),
                    matching: find.widgetWithText(MushafWord, word),
                  )
                  .first,
            )
            .color;
        await open(tester);
        await tester.longPress(find.text('d'));
        await tester.pumpAndSettle();
        expect(colorOf('c'), MushafColors.dark.chosen);
        expect(colorOf('a'), MushafColors.dark.ink);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(colorOf('c'), MushafColors.dark.ink);
      },
    );

    testWidgets('the button opens the tafsir of the whole page', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byType(PageView));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تفسير الصفحة'));
      await tester.pumpAndSettle();
      expect(find.text('one', findRichText: true), findsOneWidget);
      expect(find.textContaining('quote', findRichText: true), findsOneWidget);
      expect(find.text('four', findRichText: true), findsNothing);
    });

    testWidgets('without the file the sheet says so', (tester) async {
      when(
        () => tafsirs.getReadings(any(), any()),
      ).thenAnswer((_) async => const Left(ContentFailure()));
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      expect(find.text('ماقدرناش نقرا ملف التفسير.'), findsOneWidget);
    });

    testWidgets('a colour marks the ayah, and again removes it', (
      tester,
    ) async {
      const mark = (ayah: (surah: 1, ayah: 2), color: BookmarkColor.green);
      when(
        () => repository.saveBookmark(any()),
      ).thenAnswer((_) async => const Right([mark]));
      when(
        () => repository.removeBookmark(any()),
      ).thenAnswer((_) async => const Right([]));
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('علامة خضرا'));
      await tester.pumpAndSettle();
      verify(() => repository.saveBookmark(mark)).called(1);
      await tester.tap(find.byTooltip('علامة خضرا'));
      await tester.pumpAndSettle();
      verify(() => repository.removeBookmark(mark.ayah)).called(1);
    });

    testWidgets('copying gives the text of the ayah', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('نسخ'));
      await tester.pump();
      // One text of the source for 2 and 3, so both are named.
      expect(
        copied,
        startsWith('التفسير الميسر، أ، الآيات ٢ إلى ٣\n\ntwo quote three'),
      );
      // The message leaves by itself after a while.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('sharing a page starts with its title', (tester) async {
      await open(tester);
      await tester.tap(find.byType(PageView));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('تفسير الصفحة'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('مشاركة'));
      await tester.pump();
      final text = verify(() => tafsirs.share(captureAny())).captured.single;
      expect(
        text,
        startsWith(
          'التفسير (التفسير الميسر) من صفحة رقم ١ من المصحف الشريف :\n',
        ),
      );
    });

    testWidgets('a text that is too long is not shared', (tester) async {
      when(() => tafsirs.getReadings(any(), any())).thenAnswer(
        (_) async => Right([
          (
            ayat: const [(surah: 1, ayah: 2)],
            text: TafsirText(
              body: [(text: 'x' * 100001, style: TafsirStyle.plain)],
            ),
          ),
        ]),
      );
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('مشاركة'));
      await tester.pump();
      verifyNever(() => tafsirs.share(any()));
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('the list says that a download is for the whole Mushaf', (
      tester,
    ) async {
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التفسير الميسر'));
      await tester.pumpAndSettle();
      expect(find.textContaining('كامل للمصحف كله'), findsOneWidget);
    });

    testWidgets('choosing a tafsir downloads it, then shows it', (
      tester,
    ) async {
      when(
        () => tafsirs.download(any(), onProgress: any(named: 'onProgress')),
      ).thenAnswer((_) async => const Right(unit));
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التفسير الميسر'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تفسير السعدي'));
      await tester.pumpAndSettle();
      verify(() => tafsirs.setChosen(TafsirBook.saadi)).called(1);
      verify(() => tafsirs.getReadings(TafsirBook.saadi, any())).called(1);
      expect(find.text('تفسير الطبري'), findsNothing);
    });

    testWidgets('a download without the internet keeps the old tafsir', (
      tester,
    ) async {
      when(
        () => tafsirs.download(any(), onProgress: any(named: 'onProgress')),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التفسير الميسر'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تفسير السعدي'));
      await tester.pumpAndSettle();
      expect(tafsirCubit.state.book, TafsirBook.muyassar);
      // In the list, and as a message for when the sheet is closed.
      expect(find.textContaining('اتأكد من النت'), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });

    testWidgets('a damaged book can be downloaded again', (tester) async {
      when(
        () => tafsirs.getInstalled(),
      ).thenAnswer((_) async => Right(TafsirBook.values.toSet()));
      when(
        () => tafsirs.getChosen(),
      ).thenAnswer((_) async => const Right(TafsirBook.saadi));
      when(
        () => tafsirs.getReadings(any(), any()),
      ).thenAnswer((_) async => const Left(ContentFailure()));
      when(
        () => tafsirs.download(any(), onProgress: any(named: 'onProgress')),
      ).thenAnswer((_) async {
        when(
          () => tafsirs.getReadings(any(), any()),
        ).thenAnswer((_) async => Right(tafsir.readingsOf([2])));
        return const Right(unit);
      });
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('نزّله من الأول'));
      await tester.pumpAndSettle();
      expect(find.textContaining('quote', findRichText: true), findsOneWidget);
    });

    test(
      'the end of the download is shown while the book is prepared',
      () async {
        when(
          () => tafsirs.download(any(), onProgress: any(named: 'onProgress')),
        ).thenAnswer((call) async {
          final onProgress =
              call.namedArguments[#onProgress] as void Function(double);
          onProgress(.995);
          onProgress(1);
          expect(tafsirCubit.state.progress, 1);
          return const Right(unit);
        });
        await tafsirCubit.choose(TafsirBook.saadi);
        expect(tafsirCubit.state.book, TafsirBook.saadi);
      },
    );

    test('a choice that is not saved is a failure', () async {
      when(
        () => tafsirs.setChosen(any()),
      ).thenAnswer((_) async => const Left(NativeFailure('quran')));
      await tafsirCubit.choose(TafsirBook.muyassar);
      expect(tafsirCubit.state.choiceFailure, isA<NativeFailure>());
    });

    testWidgets('a bookmark that is not saved says so', (tester) async {
      when(
        () => repository.saveBookmark(any()),
      ).thenAnswer((_) async => const Left(NativeFailure('quran')));
      await open(tester);
      await tester.longPress(find.text('d'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('علامة خضرا'));
      await tester.pump();
      await tester.pump();
      expect(find.text('ماقدرناش نحفظ آخر تغيير.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  });

  // The files are not in git: see assets/tafsir/README.md.
  final file = File('assets/tafsir/muyassar.json');
  final pages = File('assets/mushaf/pages.json');
  test(
    'the real file covers every ayah once',
    skip: file.existsSync() && pages.existsSync()
        ? false
        : 'assets/tafsir or assets/mushaf is missing',
    () {
      final real = muyassarFromFile(file.readAsStringSync());
      final surahs = mushafFromFile(pages.readAsStringSync()).surahs;
      expect(
        real.map((surah) => surah.ayat.length),
        surahs.map((surah) => surah.ayatCount),
      );
    },
  );
}
