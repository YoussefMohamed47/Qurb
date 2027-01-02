import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';

abstract class TafsirRepository {
  /// What [book] says about [ayat], with the fonts that it needs.
  Future<Either<Failure, List<TafsirReading>>> getReadings(
    TafsirBook book,
    Set<AyahRef> ayat,
  );

  /// The books that can be read without the internet.
  Future<Either<Failure, Set<TafsirBook>>> getInstalled();

  /// [onProgress] goes from 0 to 1.
  Future<Either<Failure, Unit>> download(
    TafsirBook book, {
    required void Function(double) onProgress,
  });

  Future<Either<Failure, TafsirBook>> getChosen();

  Future<Either<Failure, Unit>> setChosen(TafsirBook book);

  /// Opens the phone's list of apps to share [text] with.
  Future<Either<Failure, Unit>> share(String text);
}
