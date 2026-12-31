import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/widgets/domain/widget_repository.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';

class GetWidgetsUseCase {
  const GetWidgetsUseCase(this._repository);
  final WidgetRepository _repository;

  Future<Either<Failure, List<PlacedWidget>>> call() =>
      _repository.getWidgets();
}

class GetWidgetPictureUseCase {
  const GetWidgetPictureUseCase(this._repository);
  final WidgetRepository _repository;

  Future<Either<Failure, Uint8List?>> call(int id, WidgetSettings settings) =>
      _repository.getPicture(id, settings);
}

class SaveWidgetUseCase {
  const SaveWidgetUseCase(this._repository);
  final WidgetRepository _repository;

  Future<Either<Failure, Unit>> call(int id, WidgetSettings settings) =>
      _repository.save(id, settings);
}
