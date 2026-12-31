import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/widgets/data/widget_data_source.dart';
import 'package:qurb/features/widgets/data/widget_mapper.dart';
import 'package:qurb/features/widgets/domain/widget_repository.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';

class WidgetRepositoryImpl implements WidgetRepository {
  const WidgetRepositoryImpl(this._source);

  final WidgetDataSource _source;

  @override
  Future<Either<Failure, List<PlacedWidget>>> getWidgets() => guardNative(
    () async => [
      for (final map in await _source.getWidgets())
        widgetFromMap(map! as Map<Object?, Object?>),
    ],
  );

  @override
  Future<Either<Failure, Uint8List?>> getPicture(
    int id,
    WidgetSettings settings,
  ) => guardNative(() => _source.getPicture(id, settingsToMap(settings)));

  @override
  Future<Either<Failure, Unit>> save(int id, WidgetSettings settings) =>
      guardNative(() async {
        await _source.save(id, settingsToMap(settings));
        return unit;
      });
}
