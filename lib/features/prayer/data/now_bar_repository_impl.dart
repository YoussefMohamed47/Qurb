import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:qurb/core/error/failure.dart';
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
      _guard(() async => statusFromMap(await _source.getStatus()));

  @override
  Future<Either<Failure, Unit>> setVariant(NowBarVariant variant) =>
      _send('setVariant', nativeName(variant));

  @override
  Future<Either<Failure, Unit>> setMethod(String method) =>
      _send('setMethod', method);

  @override
  Future<Either<Failure, Unit>> setOffset(Prayer prayer, int minutes) =>
      _send('setOffset', {'prayer': nativeName(prayer), 'minutes': minutes});

  @override
  Future<Either<Failure, Unit>> requestAccess(Access access) =>
      _send('request', access.name);

  @override
  Future<Either<Failure, bool>> checkLocation() async {
    final answer = await _guard(() => _source.call<bool>('checkLocation'));
    // No answer is not "no place found": the installed native side is older than this code.
    return answer.flatMap(
      (found) =>
          found == null ? const Left(NativeFailure('no_answer')) : Right(found),
    );
  }

  @override
  Future<Either<Failure, bool>> openPromotionSettings() => _guard(
    () async => await _source.call<bool>('openPromotionSettings') ?? false,
  );

  Future<Either<Failure, Unit>> _send(String method, [Object? arguments]) =>
      _guard(() async {
        await _source.call<void>(method, arguments);
        return unit;
      });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on PlatformException catch (error) {
      return Left(NativeFailure(error.message ?? error.code));
    } on MissingPluginException {
      return const Left(NativeFailure('missing_plugin'));
    }
  }
}
