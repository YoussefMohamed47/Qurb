import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/quran/data/tafsir_data_source.dart';
import 'package:qurb/features/quran/data/tafsir_mapper.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';
import 'package:qurb/features/quran/domain/tafsir_repository.dart';

class TafsirRepositoryImpl implements TafsirRepository {
  TafsirRepositoryImpl(this._source);

  final TafsirDataSource _source;
  List<TafsirSurah>? _muyassar;

  /// The last surah of a large book, for turning from ayah to ayah in it.
  (TafsirBook, TafsirSurah)? _last;

  @override
  Future<Either<Failure, List<TafsirReading>>> getReadings(
    TafsirBook book,
    Set<AyahRef> ayat,
  ) => _guard(
    () async => [
      for (final surah in {for (final ayah in ayat) ayah.surah})
        ...(await _surah(book, surah)).readingsOf([
          for (final ayah in ayat)
            if (ayah.surah == surah) ayah.ayah,
        ]),
    ],
  );

  Future<TafsirSurah> _surah(TafsirBook book, int surah) async {
    if (book == TafsirBook.muyassar) {
      if (_muyassar == null) {
        await _source.loadQuoteFont();
        _muyassar = muyassarFromFile(await _source.readMuyassar());
      }
      return _muyassar![surah - 1];
    }
    if (_last case (
      final lastBook,
      final last,
    ) when lastBook == book && last.number == surah) {
      return last;
    }
    final read = await _source.readSurah(book, surah);
    _last = (book, read);
    return read;
  }

  @override
  Future<Either<Failure, Set<TafsirBook>>> getInstalled() =>
      _guard(() async => {TafsirBook.muyassar, ...await _source.installed()});

  @override
  Future<Either<Failure, Unit>> download(
    TafsirBook book, {
    required void Function(double) onProgress,
  }) => _guard(() async {
    await _source.download(book, onProgress: onProgress);
    return unit;
  });

  @override
  Future<Either<Failure, TafsirBook>> getChosen() => guardNative(() async {
    final name = await _source.chosen();
    return TafsirBook.values.asNameMap()[name] ?? TafsirBook.muyassar;
  });

  @override
  Future<Either<Failure, Unit>> setChosen(TafsirBook book) =>
      guardNative(() async {
        await _source.setChosen(book.name);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> share(String text) => guardNative(() async {
    await _source.share(text);
    return unit;
  });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on FileSystemException catch (error) {
      debugPrint('A file of a tafsir: $error');
      return const Left(StorageFailure());
    } on IOException catch (error) {
      debugPrint('The download of a tafsir: $error');
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(NetworkFailure());
      // A missing asset is a FlutterError and a wrong shape is a TypeError, so errors are caught too.
    } catch (error) {
      debugPrint('The text of a tafsir cannot be read: $error');
      return const Left(ContentFailure());
    }
  }
}
