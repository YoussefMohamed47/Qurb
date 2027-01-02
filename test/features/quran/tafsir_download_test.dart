import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/data/quranpedia_tafsir.dart';
import 'package:qurb/features/quran/data/tafsir_data_source.dart';
import 'package:qurb/features/quran/data/tafsir_repository_impl.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';

// Letters in place of the text of a tafsir. The second page is about both ayat.
Map<String, Object?> _page(String text, int page) => {
  'text': text,
  'part': '2',
  'page': page,
};

final _book = {
  'book': {'id': 3},
  'ayahs': [
    {
      'surah': 1,
      'ayah': 1,
      'content': [_page('one', 10), _page('both', 11)],
    },
    {
      'surah': 1,
      'ayah': 2,
      'content': [_page('both', 11)],
    },
  ],
};

void main() {
  group('the text of a page', () {
    test('loses its tags and keeps its words', () {
      final (body, notes) = partsOfHtml(
        '<h3>head</h3><span class="book-ayah text-primary">ayah</span> text'
        '<br />\rnext<new>word</new><div class="foot-notes">\r(1) note</div>',
      );
      expect(body, [
        (text: 'head\n', style: TafsirStyle.bold),
        (text: 'ayah', style: TafsirStyle.ayah),
        (text: ' text\nnextword', style: TafsirStyle.plain),
      ]);
      expect(notes, [(text: '(1) note', style: TafsirStyle.plain)]);
    });

    test('puts a line of a poem on a line of its own', () {
      final (body, _) = partsOfHtml(
        "a<table class='poem'><tr><td>b</td><td>c</td></tr></table>d",
      );
      expect(body.map((part) => part.text), [
        'a\n',
        'b\u2003\u2003c\u2003\u2003\n',
        'd',
      ]);
    });
  });

  group('a book', () {
    test('has a page that two ayat share once', () {
      final surah = quranpediaTafsir(_book, id: 3, ayatCount: 2).single;
      expect(surah.texts, hasLength(2));
      expect(surah.ayat, [
        [0, 1],
        [1],
      ]);
      expect((surah.texts[1].volume, surah.texts[1].page), (2, 11));
    });

    test('with a missing ayah is refused', () {
      expect(
        () => quranpediaTafsir(_book, id: 3, ayatCount: 3),
        throwsFormatException,
      );
    });

    test('with another number is refused', () {
      expect(
        () => quranpediaTafsir(_book, id: 4, ayatCount: 2),
        throwsFormatException,
      );
    });
  });

  group('a download', () {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('qurb/quran');
    late Directory folder;
    late HttpServer server;
    late String checksum;
    late TafsirRepositoryImpl repository;

    setUp(() async {
      // The test framework answers every request by itself. These tests have their own server.
      HttpOverrides.global = null;
      folder = await Directory.systemTemp.createTemp('tafsir');
      addTearDown(() => folder.delete(recursive: true));
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => folder.path,
      );
      final bytes = gzip.encode(utf8.encode(jsonEncode(_book)));
      checksum = '${sha256.convert(bytes)}';
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) {
        const name = 'tafsir-book-3.json.gz';
        final response = request.response;
        if (request.uri.path.endsWith('manifest.json')) {
          final list = utf8.encode(
            jsonEncode({
              'files': [
                {'name': name, 'bytes': bytes.length, 'sha256': checksum},
              ],
            }),
          );
          // The real site does this too.
          final encodings = request.headers.value('accept-encoding') ?? '';
          final isZipped = encodings.contains('gzip');
          if (isZipped) response.headers.set('content-encoding', 'gzip');
          response.add(isZipped ? gzip.encode(list) : list);
        } else if (request.uri.path.endsWith(name)) {
          response.add(bytes);
        } else {
          response.statusCode = HttpStatus.notFound;
        }
        response.close();
      });
      repository = TafsirRepositoryImpl(
        TafsirDataSource(
          server: Uri.parse('http://127.0.0.1:${server.port}/'),
          ayatCount: 2,
        ),
      );
    });

    Future<Failure?> download() async => (await repository.download(
      TafsirBook.saadi,
      onProgress: (_) {},
    )).fold((failure) => failure, (_) => null);

    Future<Set<TafsirBook>> installed() async =>
        (await repository.getInstalled()).getOrElse(() => {});

    test('can be read afterwards', () async {
      expect(await download(), isNull);
      expect(await installed(), contains(TafsirBook.saadi));
      final readings = await repository.getReadings(TafsirBook.saadi, {
        (surah: 1, ayah: 2),
      });
      expect(readings.getOrElse(() => []).single.text.body.single.text, 'both');
    });

    test('with another checksum is refused and leaves nothing', () async {
      checksum = 'other';
      expect(await download(), isA<ContentFailure>());
      expect(await installed(), {TafsirBook.muyassar});
      expect(Directory('${folder.path}/tafsir').listSync(), isEmpty);
    });

    test('that cannot be written ends with a failure', () async {
      await installed();
      // A folder in the place of the file, as a phone that refuses the write.
      await Directory('${folder.path}/tafsir/saadi.gz').create();
      expect(
        await download().timeout(const Duration(seconds: 5)),
        isA<StorageFailure>(),
      );
    });

    test('again replaces a damaged book', () async {
      await download();
      final surah = File('${folder.path}/tafsir/saadi/1.json');
      await surah.writeAsString('');
      const ayat = {(surah: 1, ayah: 2)};
      final damaged = await repository.getReadings(TafsirBook.saadi, ayat);
      expect(damaged.isLeft(), isTrue);
      expect(await download(), isNull);
      final repaired = await repository.getReadings(TafsirBook.saadi, ayat);
      expect(repaired.isRight(), isTrue);
    });

    test('that was cut short leaves nothing when the app opens', () async {
      final left = Directory('${folder.path}/tafsir');
      await File('${left.path}/saadi/unfinished').create(recursive: true);
      await File('${left.path}/saadi.gz').writeAsString('x');
      expect(await installed(), {TafsirBook.muyassar});
      expect(left.listSync(), isEmpty);
    });

    test('without the server is a network failure', () async {
      await server.close(force: true);
      expect(await download(), isA<NetworkFailure>());
    });
  });
}
