import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/domain/adhkar_repository.dart';

part 'adhkar_state.freezed.dart';

/// Loading while [book] and [failure] are null.
@freezed
abstract class AdhkarState with _$AdhkarState {
  const factory AdhkarState({
    AdhkarBook? book,
    @Default({}) TodayProgress progress,
    Failure? failure,
  }) = _AdhkarState;

  const AdhkarState._();

  Map<int, int> doneIn(Reading reading) => progress[reading.key] ?? const {};
}
