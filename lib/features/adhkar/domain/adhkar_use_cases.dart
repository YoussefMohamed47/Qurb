import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/domain/adhkar_repository.dart';

class GetAdhkarBookUseCase {
  const GetAdhkarBookUseCase(this._repository);
  final AdhkarRepository _repository;

  Future<Either<Failure, AdhkarBook>> call() => _repository.getBook();
}

class GetAdhkarProgressUseCase {
  const GetAdhkarProgressUseCase(this._repository);
  final AdhkarRepository _repository;

  Future<Either<Failure, TodayProgress>> call() => _repository.getProgress();
}

class SaveAdhkarProgressUseCase {
  const SaveAdhkarProgressUseCase(this._repository);
  final AdhkarRepository _repository;

  Future<Either<Failure, Unit>> call(String key, Map<int, int> done) =>
      _repository.saveProgress(key, done);
}

class WatchReadingRequestsUseCase {
  const WatchReadingRequestsUseCase(this._repository);
  final AdhkarRepository _repository;

  Stream<void> call() => _repository.requests;
}

class TakeReadingRequestUseCase {
  const TakeReadingRequestUseCase(this._repository);
  final AdhkarRepository _repository;

  Future<Either<Failure, String?>> call() => _repository.takeRequest();
}
