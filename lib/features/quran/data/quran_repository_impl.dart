import 'dart:isolate';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/quran/data/mushaf_mapper.dart';
import 'package:qurb/features/quran/data/quran_data_source.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/quran_repository.dart';
import 'package:qurb/features/quran/domain/quran_search.dart';

class QuranRepositoryImpl implements QuranRepository {
  QuranRepositoryImpl(this._source);

  final QuranDataSource _source;
  final _fonts = <int, Future<void>>{};
  Mushaf? _mushaf;
  Future<QuranSearch>? _search;

  @override
  Future<Either<Failure, Mushaf>> getMushaf() => _guardContent(
    () async => _mushaf ??= mushafFromFile(await _source.readPages()),
  );

  @override
  Future<Either<Failure, Unit>> loadPageFont(
    int page,
  ) => _guardContent(() async {
    // Flutter never frees a font, so each one is loaded once, also when it is asked for twice at once.
    try {
      await (_fonts[page] ??= _source.loadPageFont(page));
    } catch (_) {
      _fonts.remove(page)?.ignore();
      rethrow;
    }
    return unit;
  });

  @override
  Future<Either<Failure, AyahRef?>> getPlace() => guardNative(() async {
    final place = await _source.getPlace();
    if (place == null) return null;
    return (surah: place['surah']! as int, ayah: place['ayah']! as int);
  });

  @override
  Future<Either<Failure, Unit>> savePlace(AyahRef ayah) =>
      guardNative(() async {
        await _source.savePlace(ayah.surah, ayah.ayah);
        return unit;
      });

  @override
  Future<Either<Failure, List<Bookmark>>> getBookmarks() =>
      guardNative(() async => _bookmarks(await _source.getBookmarks()));

  @override
  Future<Either<Failure, List<Bookmark>>> saveBookmark(Bookmark bookmark) {
    final (surah: surah, ayah: ayah) = bookmark.ayah;
    return guardNative(
      () async => _bookmarks(
        await _source.saveBookmark(surah, ayah, nativeName(bookmark.color)),
      ),
    );
  }

  @override
  Future<Either<Failure, List<Bookmark>>> removeBookmark(AyahRef ayah) =>
      guardNative(
        () async =>
            _bookmarks(await _source.removeBookmark(ayah.surah, ayah.ayah)),
      );

  List<Bookmark> _bookmarks(List<Object?> saved) => [
    for (final mark in saved.cast<Map<Object?, Object?>>())
      (
        ayah: (surah: mark['surah']! as int, ayah: mark['ayah']! as int),
        color: BookmarkColor.values.firstWhere(
          (color) => nativeName(color) == mark['color'],
        ),
      ),
  ];

  @override
  Future<Either<Failure, QuranSearch>> getSearch() => guardNative(() async {
    try {
      return await (_search ??= _loadSearch());
    } catch (_) {
      _search = null;
      rethrow;
    }
  });

  Future<QuranSearch> _loadSearch() async => _searchIn([
    for (final ayah in (await _source.getAyat()).cast<List<Object?>>())
      Ayah(
        (surah: ayah[0]! as int, ayah: ayah[1]! as int),
        ayah[2]! as String,
        isSettled: ayah[3]! as bool,
      ),
  ]);

  /// Away from the screen, because it goes through every letter of the Quran.
  static Future<QuranSearch> _searchIn(List<Ayah> ayat) =>
      Isolate.run(() => QuranSearch(ayat));

  @override
  Future<Either<Failure, bool>> isDark() => guardNative(_source.isDark);

  @override
  Future<Either<Failure, Unit>> setDark(bool isDark) => guardNative(() async {
    await _source.setDark(isDark);
    return unit;
  });

  @override
  Future<Either<Failure, bool>> isFridayMorning() =>
      guardNative(_source.isFridayMorning);

  @override
  Future<Either<Failure, Unit>> sharePage(
    int page,
    Uint8List png, {
    String? text,
  }) => guardNative(() async {
    await _source.sharePage(page, png, text);
    return unit;
  });

  Future<Either<Failure, T>> _guardContent<T>(
    Future<T> Function() action,
  ) async {
    try {
      return Right(await action());
      // A missing asset is a FlutterError and a wrong shape is a TypeError, so errors are caught too.
    } catch (error, stack) {
      debugPrint('The files of the Mushaf cannot be read: $error\n$stack');
      return const Left(ContentFailure());
    }
  }
}
