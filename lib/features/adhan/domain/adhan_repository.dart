import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhan/domain/adhan_settings.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

abstract class AdhanRepository {
  /// Fires when a preview ends by itself, or a call takes the sound.
  Stream<void> get previewEnded;

  Future<Either<Failure, AdhanSettings>> getSettings();
  Future<Either<Failure, Unit>> setOff(Set<Prayer> prayers);
  Future<Either<Failure, Unit>> setVirtueOff(Set<Prayer> prayers);
  Future<Either<Failure, Unit>> setExtraOff(Set<ExtraTime> extras);

  /// No [voiceId] means random.
  Future<Either<Failure, Unit>> setVoice(
    String? voiceId, {
    required bool isFajr,
  });

  /// False when it could not play.
  Future<Either<Failure, bool>> preview(String voiceId);
  Future<Either<Failure, Unit>> stopPreview();
}
