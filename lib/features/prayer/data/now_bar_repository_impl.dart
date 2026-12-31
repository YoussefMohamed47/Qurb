import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/prayer/data/now_bar_data_source.dart';
import 'package:qurb/features/prayer/data/now_bar_status_mapper.dart';
import 'package:qurb/features/prayer/domain/now_bar_repository.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

class NowBarRepositoryImpl implements NowBarRepository {
  NowBarRepositoryImpl(this._source);

  final NowBarDataSource _source;

  @override
  Stream<void> get changes => _source.changes;

  @override
  Future<Either<Failure, NowBarStatus>> getStatus() =>
      guardNative(() async => statusFromMap(await _source.getStatus()));

  @override
  Future<Either<Failure, Unit>> showAgain() => _send('showAgain');

  @override
  Future<Either<Failure, Unit>> setMethod(String method) =>
      _send('setMethod', method);

  @override
  Future<Either<Failure, Unit>> setOffset(Prayer prayer, int minutes) =>
      _send('setOffset', {'prayer': nativeName(prayer), 'minutes': minutes});

  @override
  Future<Either<Failure, Unit>> setHijriAdjustment(int days) =>
      _send('setHijriAdjustment', days);

  @override
  Future<Either<Failure, Unit>> setHiddenDateParts(Set<DatePart> parts) =>
      _send('setHiddenDateParts', parts.map(nativeName).toList());

  @override
  Future<Either<Failure, Unit>> setHomeExtraTimes(Set<ExtraTime> extras) =>
      _send('setHomeExtraTimes', extras.map(nativeName).toList());

  @override
  Future<Either<Failure, Unit>> setNowBarExtraTimes(Set<ExtraTime> extras) =>
      _send('setNowBarExtraTimes', extras.map(nativeName).toList());

  @override
  Future<Either<Failure, Unit>> setHourlyDhikr({required bool isOn}) =>
      _send('setHourlyDhikr', isOn);

  @override
  Future<Either<Failure, Unit>> requestAccess(Access access) =>
      _send('request', access.name);

  @override
  Future<Either<Failure, LocationCheck>> checkLocation() async {
    final answer = await guardNative(
      () => _source.call<String>('checkLocation'),
    );
    // No answer is not "no place found": the installed native side is older than this code.
    return answer.flatMap(
      (name) => name == null
          ? const Left(NativeFailure('no_answer'))
          : Right(locationCheckFromName(name)),
    );
  }

  @override
  Future<Either<Failure, bool>> openQuranSource() => guardNative(
    () async => await _source.call<bool>('openQuranSource') ?? false,
  );

  @override
  Future<Either<Failure, bool>> openPromotionSettings() => guardNative(
    () async => await _source.call<bool>('openPromotionSettings') ?? false,
  );

  Future<Either<Failure, Unit>> _send(String method, [Object? arguments]) =>
      guardNative(() async {
        await _source.call<void>(method, arguments);
        return unit;
      });
}
