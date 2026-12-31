import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

abstract class NowBarRepository {
  /// Fires when the native side saves something new, such as a location.
  Stream<void> get changes;

  Future<Either<Failure, NowBarStatus>> getStatus();

  /// Brings back a notification that was swiped away.
  Future<Either<Failure, Unit>> showAgain();

  Future<Either<Failure, Unit>> setMethod(String method);
  Future<Either<Failure, Unit>> setOffset(Prayer prayer, int minutes);
  Future<Either<Failure, Unit>> setHijriAdjustment(int days);
  Future<Either<Failure, Unit>> setHiddenDateParts(Set<DatePart> parts);
  Future<Either<Failure, Unit>> setHomeExtraTimes(Set<ExtraTime> extras);
  Future<Either<Failure, Unit>> setNowBarExtraTimes(Set<ExtraTime> extras);
  Future<Either<Failure, Unit>> requestAccess(Access access);

  /// Posts the adhan notification of [prayer] now, to test it.
  Future<Either<Failure, Unit>> tryAdhan(Prayer prayer);

  /// False when the phone could not find a place.
  Future<Either<Failure, bool>> checkLocation();

  /// Opens the site of the Quran text. False when the phone has no browser.
  Future<Either<Failure, bool>> openQuranSource();

  /// False when this phone has no such settings screen.
  Future<Either<Failure, bool>> openPromotionSettings();
}
