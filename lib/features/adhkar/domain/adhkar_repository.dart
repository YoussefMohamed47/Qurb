import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';

/// How often each dhikr was said today: by [Reading.key], then by the number of the dhikr.
typedef TodayProgress = Map<String, Map<int, int>>;

abstract class AdhkarRepository {
  Future<Either<Failure, AdhkarBook>> getBook();

  Future<Either<Failure, TodayProgress>> getProgress();

  /// Fires when a notification or the Now Bar asks for a chapter while the app is open.
  Stream<void> get requests;

  /// The [Reading.key] of the chapter that was asked for, or null. Each request is given once.
  Future<Either<Failure, String?>> takeRequest();

  Future<Either<Failure, Unit>> saveProgress(String key, Map<int, int> done);
}
