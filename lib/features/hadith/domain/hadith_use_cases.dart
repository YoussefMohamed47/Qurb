import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/hadith/domain/hadith.dart';
import 'package:qurb/features/hadith/domain/hadith_repository.dart';

class WatchHadithRequestsUseCase {
  const WatchHadithRequestsUseCase(this._repository);
  final HadithRepository _repository;

  Stream<void> call() => _repository.requests;
}

class TakeHadithRequestUseCase {
  const TakeHadithRequestUseCase(this._repository);
  final HadithRepository _repository;

  Future<Either<Failure, Hadith?>> call() => _repository.takeRequest();
}

/// Never without its source and grade.
class ShareHadithUseCase {
  const ShareHadithUseCase(this._repository);
  final HadithRepository _repository;

  Future<Either<Failure, Unit>> call(Hadith hadith) =>
      _repository.share(hadith.withSource);
}
