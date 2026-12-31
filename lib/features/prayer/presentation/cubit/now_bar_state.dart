import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

part 'now_bar_state.freezed.dart';

/// Loading while both fields are null. A failure keeps the last status on screen.
@freezed
abstract class NowBarState with _$NowBarState {
  const factory NowBarState({
    NowBarStatus? status,
    Failure? failure,
    @Default(false) bool isLocating,
  }) = _NowBarState;
}
