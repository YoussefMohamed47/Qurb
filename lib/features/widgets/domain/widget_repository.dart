import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';

abstract class WidgetRepository {
  Future<Either<Failure, List<PlacedWidget>>> getWidgets();

  /// The widget as the phone would draw it. Null while the place is unknown.
  Future<Either<Failure, Uint8List?>> getPicture(
    int id,
    WidgetSettings settings,
  );

  Future<Either<Failure, Unit>> save(int id, WidgetSettings settings);
}
