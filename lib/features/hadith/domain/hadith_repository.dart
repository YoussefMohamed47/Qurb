import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/hadith/domain/hadith.dart';

abstract class HadithRepository {
  /// Fires when a notification asks for its hadith while the app is open.
  Stream<void> get requests;

  /// The hadith that was asked for, or null. Each request is given once.
  Future<Either<Failure, Hadith?>> takeRequest();

  /// Opens the phone's own list of apps to share [text] with.
  Future<Either<Failure, Unit>> share(String text);
}
