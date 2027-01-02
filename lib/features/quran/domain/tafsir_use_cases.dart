import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';
import 'package:qurb/features/quran/domain/tafsir_repository.dart';

class GetTafsirUseCase {
  const GetTafsirUseCase(this._repository);
  final TafsirRepository _repository;

  Future<Either<Failure, List<TafsirReading>>> call(
    TafsirBook book,
    Set<AyahRef> ayat,
  ) => _repository.getReadings(book, ayat);
}

class GetInstalledTafsirsUseCase {
  const GetInstalledTafsirsUseCase(this._repository);
  final TafsirRepository _repository;

  Future<Either<Failure, Set<TafsirBook>>> call() => _repository.getInstalled();
}

class DownloadTafsirUseCase {
  const DownloadTafsirUseCase(this._repository);
  final TafsirRepository _repository;

  Future<Either<Failure, Unit>> call(
    TafsirBook book, {
    required void Function(double) onProgress,
  }) => _repository.download(book, onProgress: onProgress);
}

class GetChosenTafsirUseCase {
  const GetChosenTafsirUseCase(this._repository);
  final TafsirRepository _repository;

  Future<Either<Failure, TafsirBook>> call() => _repository.getChosen();
}

class SetChosenTafsirUseCase {
  const SetChosenTafsirUseCase(this._repository);
  final TafsirRepository _repository;

  Future<Either<Failure, Unit>> call(TafsirBook book) =>
      _repository.setChosen(book);
}

class ShareTafsirUseCase {
  const ShareTafsirUseCase(this._repository);
  final TafsirRepository _repository;

  Future<Either<Failure, Unit>> call(String text) => _repository.share(text);
}
