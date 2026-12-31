import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';

part 'widget_edit_state.freezed.dart';

/// Loading while [widgets] and [failure] are null. [drafts] holds what is not saved yet, by widget,
/// so moving to another widget loses nothing.
@freezed
abstract class WidgetEditState with _$WidgetEditState {
  const factory WidgetEditState({
    List<PlacedWidget>? widgets,
    int? selectedId,
    @Default({}) Map<int, WidgetSettings> drafts,
    Uint8List? picture,
    @Default(false) bool isPlaceUnknown,
    Failure? failure,
  }) = _WidgetEditState;

  const WidgetEditState._();

  PlacedWidget? get selected =>
      widgets?.where((widget) => widget.id == selectedId).firstOrNull;

  WidgetSettings? get settings => drafts[selectedId] ?? selected?.settings;

  bool get hasChanges => settings != selected?.settings;
}
