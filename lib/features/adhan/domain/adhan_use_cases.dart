import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhan/domain/adhan_repository.dart';
import 'package:qurb/features/adhan/domain/adhan_settings.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

class GetAdhanSettingsUseCase {
  const GetAdhanSettingsUseCase(this._repository);
  final AdhanRepository _repository;

  Future<Either<Failure, AdhanSettings>> call() => _repository.getSettings();
}

class SetAdhanOffUseCase {
  const SetAdhanOffUseCase(this._repository);
  final AdhanRepository _repository;

  Future<Either<Failure, Unit>> call(Set<Prayer> prayers) =>
      _repository.setOff(prayers);
}

class SetVirtueOffUseCase {
  const SetVirtueOffUseCase(this._repository);
  final AdhanRepository _repository;

  Future<Either<Failure, Unit>> call(Set<Prayer> prayers) =>
      _repository.setVirtueOff(prayers);
}

class SetExtraNoticeOffUseCase {
  const SetExtraNoticeOffUseCase(this._repository);
  final AdhanRepository _repository;

  Future<Either<Failure, Unit>> call(Set<ExtraTime> extras) =>
      _repository.setExtraOff(extras);
}

class SetVoiceUseCase {
  const SetVoiceUseCase(this._repository);
  final AdhanRepository _repository;

  Future<Either<Failure, Unit>> call(String? voiceId, {required bool isFajr}) =>
      _repository.setVoice(voiceId, isFajr: isFajr);
}

class PreviewVoiceUseCase {
  const PreviewVoiceUseCase(this._repository);
  final AdhanRepository _repository;

  Future<Either<Failure, bool>> call(String voiceId) =>
      _repository.preview(voiceId);
}

class StopPreviewUseCase {
  const StopPreviewUseCase(this._repository);
  final AdhanRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.stopPreview();
}

class WatchPreviewEndUseCase {
  const WatchPreviewEndUseCase(this._repository);
  final AdhanRepository _repository;

  Stream<void> call() => _repository.previewEnded;
}
