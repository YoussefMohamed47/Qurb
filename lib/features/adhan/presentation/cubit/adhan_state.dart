import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhan/domain/adhan_settings.dart';

part 'adhan_state.freezed.dart';

/// Loading while [settings] and [failure] are null. A failure keeps the last settings on screen.
@freezed
abstract class AdhanState with _$AdhanState {
  const factory AdhanState({
    AdhanSettings? settings,

    /// The id of the voice that plays now, to hear it before choosing it.
    String? playing,
    Failure? failure,
  }) = _AdhanState;
}
