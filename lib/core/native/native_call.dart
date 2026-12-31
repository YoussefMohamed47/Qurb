import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:qurb/core/error/failure.dart';

/// The native side uses upper-case enum names.
String nativeName(Enum value) => value.name.toUpperCase();

/// Runs a platform call and turns its exceptions into a [Failure].
Future<Either<Failure, T>> guardNative<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on PlatformException catch (error) {
    return Left(NativeFailure(error.message ?? error.code));
  } on MissingPluginException {
    return const Left(NativeFailure('missing_plugin'));
  }
}
