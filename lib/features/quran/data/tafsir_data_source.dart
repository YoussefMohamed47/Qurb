import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/data/load_font.dart';
import 'package:qurb/features/quran/data/quranpedia_tafsir.dart';
import 'package:qurb/features/quran/data/tafsir_mapper.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';

/// Al-Muyassar from the app, and the downloaded tafsirs: one folder for each book, with one file for each surah.
class TafsirDataSource {
  TafsirDataSource({
    this._channel = const MethodChannel('qurb/quran'),
    Uri? server,
    this._ayatCount = 6236,
  }) : _server = server ?? Uri.parse('https://quranpedia.net/dumps/');

  final MethodChannel _channel;
  final Uri _server;
  final int _ayatCount;

  /// The numbers of the books at Quranpedia. Each edition was compared first: see docs/PHASE_4_PLAN.md.
  static const _ids = {
    TafsirBook.saadi: 3,
    TafsirBook.baghawi: 2,
    TafsirBook.ibnKathir: 331,
    TafsirBook.qurtubi: 366,
    TafsirBook.tabari: 4,
  };

  Future<String> readMuyassar() =>
      rootBundle.loadString('assets/tafsir/muyassar.json', cache: false);

  Future<void> loadQuoteFont() =>
      loadFont(rootBundle, AppFonts.quranQuote, 'assets/tafsir/hafs.ttf');

  Future<String?> chosen() => _channel.invokeMethod<String>('getTafsir');

  Future<void> setChosen(String name) =>
      _channel.invokeMethod<void>('setTafsir', name);

  Future<void> share(String text) =>
      _channel.invokeMethod<void>('shareText', text);

  Future<Directory>? _ready;

  Future<Directory> _folder() async {
    try {
      return await (_ready ??= _prepare());
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  /// This file is in the folder of a book until all of the book is there.
  static File _marker(String folder) => File('$folder/unfinished');

  /// Deletes what a download left behind when the app was closed in the middle of it. Every download waits for
  /// this, so it never deletes one that is running.
  Future<Directory> _prepare() async {
    final files = (await _channel.invokeMethod<String>('filesPath'))!;
    final folder = await Directory('$files/tafsir').create(recursive: true);
    await for (final left in folder.list()) {
      if (left.path.endsWith('.gz') || await _marker(left.path).exists()) {
        await left.delete(recursive: true);
      }
    }
    return folder;
  }

  Future<Set<TafsirBook>> installed() async {
    final folder = await _folder();
    return {
      for (final book in _ids.keys)
        if (await _isInstalled('${folder.path}/${book.name}')) book,
    };
  }

  static Future<bool> _isInstalled(String folder) async =>
      await Directory(folder).exists() && !await _marker(folder).exists();

  Future<TafsirSurah> readSurah(TafsirBook book, int surah) async {
    final path = '${(await _folder()).path}/${book.name}/$surah.json';
    return Isolate.run(
      () async => surahFromFile(surah, await File(path).readAsString()),
    );
  }

  /// Downloads a book and checks it with the SHA-256 that its site lists. The book counts only when all
  /// of it is there: see [_marker]. It replaces the book that was there.
  Future<void> download(
    TafsirBook book, {
    required void Function(double) onProgress,
  }) async {
    final folder = await _folder();
    final file = File('${folder.path}/${book.name}.gz');
    final target = Directory('${folder.path}/${book.name}');
    final marker = _marker(target.path);
    final id = _ids[book]!;
    final ayatCount = _ayatCount;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      // The checksum is of the compressed file.
      ..autoUncompress = false;
    try {
      await _fetch(client, 'tafsir-book-$id.json.gz', file, onProgress);
      await marker.create(recursive: true);
      await Isolate.run(() => _unpack(file, target, id, ayatCount));
      await marker.delete();
    } finally {
      client.close(force: true);
      if (await file.exists()) await file.delete();
      if (await marker.exists()) await target.delete(recursive: true);
    }
  }

  Future<void> _fetch(
    HttpClient client,
    String name,
    File file,
    void Function(double) onProgress,
  ) async {
    final list = await (await _get(
      client,
      'manifest.json',
    )).transform(utf8.decoder).join();
    final Map<String, Object?> listed = _listedFile(jsonDecode(list), name);
    final size = listed['bytes']! as int;

    final digest = _DigestSink();
    final hash = sha256.startChunkedConversion(digest);
    // Each write is awaited, so a full phone stops the download with an error.
    final output = await file.open(mode: FileMode.write);
    var received = 0;
    try {
      await for (final bytes in await _get(client, name)) {
        hash.add(bytes);
        await output.writeFrom(bytes);
        received += bytes.length;
        onProgress(received / size);
      }
    } finally {
      await output.close();
    }
    hash.close();
    if ('${digest.value}' != listed['sha256']) {
      throw const FormatException('Another checksum');
    }
  }

  Future<Stream<List<int>>> _get(HttpClient client, String name) async {
    const patience = Duration(seconds: 30);
    final request = await client.getUrl(_server.resolve(name));
    // Or the site compresses what it sends once more.
    request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
    final response = await request.close().timeout(patience);
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('${response.statusCode}');
    }
    return response.timeout(patience);
  }

  /// The list of the site has its files in groups.
  static Map<String, Object?> _listedFile(Object? json, String name) {
    final found = _filesIn(json).where((file) => file['name'] == name);
    return found.firstOrNull ?? (throw FormatException('No $name'));
  }

  static Iterable<Map<String, Object?>> _filesIn(Object? json) sync* {
    if (json is Map<String, Object?>) {
      if (json.containsKey('sha256')) yield json;
      yield* json.values.expand(_filesIn);
    } else if (json is List) {
      yield* json.expand(_filesIn);
    }
  }
}

/// The large books have more than 50 MB of text, so this runs away from the screen.
Future<void> _unpack(File file, Directory folder, int id, int ayatCount) async {
  final book = await file
      .openRead()
      .transform(gzip.decoder)
      .transform(utf8.decoder)
      .transform(json.decoder)
      .single;
  for (final surah in quranpediaTafsir(book, id: id, ayatCount: ayatCount)) {
    await File(
      '${folder.path}/${surah.number}.json',
    ).writeAsString(surahToFile(surah), flush: true);
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
