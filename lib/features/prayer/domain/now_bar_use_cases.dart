import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

class GetNowBarStatusUseCase {
  const GetNowBarStatusUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, NowBarStatus>> call() => _repository.getStatus();
}

class WatchNowBarChangesUseCase {
  const WatchNowBarChangesUseCase(this._repository);
  final NowBarRepository _repository;

  Stream<void> call() => _repository.changes;
}

class ShowAgainUseCase {
  const ShowAgainUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.showAgain();
}

class SetMethodUseCase {
  const SetMethodUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call(String method) =>
      _repository.setMethod(method);
}

class SetOffsetUseCase {
  const SetOffsetUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call(Prayer prayer, int minutes) =>
      _repository.setOffset(prayer, minutes);
}

class SetHijriAdjustmentUseCase {
  const SetHijriAdjustmentUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call(int days) =>
      _repository.setHijriAdjustment(days);
}

class SetHiddenDatePartsUseCase {
  const SetHiddenDatePartsUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call(Set<DatePart> parts) =>
      _repository.setHiddenDateParts(parts);
}

class SetHomeExtraTimesUseCase {
  const SetHomeExtraTimesUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call(Set<ExtraTime> extras) =>
      _repository.setHomeExtraTimes(extras);
}

class SetNowBarExtraTimesUseCase {
  const SetNowBarExtraTimesUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call(Set<ExtraTime> extras) =>
      _repository.setNowBarExtraTimes(extras);
}

class SetHourlyDhikrUseCase {
  const SetHourlyDhikrUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call({required bool isOn}) =>
      _repository.setHourlyDhikr(isOn: isOn);
}

class RequestAccessUseCase {
  const RequestAccessUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, Unit>> call(Access access) =>
      _repository.requestAccess(access);
}

class CheckLocationUseCase {
  const CheckLocationUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, LocationCheck>> call() => _repository.checkLocation();
}

class OpenQuranSourceUseCase {
  const OpenQuranSourceUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.openQuranSource();
}

class OpenPromotionSettingsUseCase {
  const OpenPromotionSettingsUseCase(this._repository);
  final NowBarRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.openPromotionSettings();
}
