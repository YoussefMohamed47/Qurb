import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/adhkar/data/adhkar_data_source.dart';
import 'package:qurb/features/adhkar/data/adhkar_mapper.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/domain/adhkar_repository.dart';

class AdhkarRepositoryImpl implements AdhkarRepository {
  AdhkarRepositoryImpl(this._source);

  final AdhkarDataSource _source;
  AdhkarBook? _book;

  @override
  Future<Either<Failure, AdhkarBook>> getBook() async {
    final loaded = _book;
    if (loaded != null) return Right(loaded);
    try {
      final (book, reviewed, quran) = await (
        _source.readBook(),
        _source.readReviewed(),
        _source.readQuran(),
      ).wait;
      return Right(
        _book = bookFromFiles(book: book, reviewed: reviewed, quran: quran),
      );
      // A missing asset is a FlutterError and a wrong shape is a TypeError, so errors are caught too.
    } catch (error, stack) {
      debugPrint('The adhkar files cannot be read: $error\n$stack');
      return const Left(ContentFailure());
    }
  }

  @override
  Stream<void> get requests => _source.requests;

  @override
  Future<Either<Failure, String?>> takeRequest() =>
      guardNative(_source.takeRequest);

  @override
  Future<Either<Failure, TodayProgress>> getProgress() => guardNative(
    () async => {
      for (final MapEntry(:key, :value)
          in (await _source.getProgress()).entries)
        key! as String: (value! as Map<Object?, Object?>).cast<int, int>(),
    },
  );

  @override
  Future<Either<Failure, Unit>> saveProgress(String key, Map<int, int> done) =>
      guardNative(() async {
        await _source.saveProgress(key, done);
        return unit;
      });
}
