import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';

part 'tafsir_state.freezed.dart';

/// Loading while [readings] and [failure] are null.
@freezed
abstract class TafsirState with _$TafsirState {
  const factory TafsirState({
    @Default(TafsirBook.muyassar) TafsirBook book,
    @Default({TafsirBook.muyassar}) Set<TafsirBook> installed,

    /// What [book] says about the open ayat.
    List<TafsirReading>? readings,

    /// [book] could not be read.
    Failure? failure,

    /// The book that is being downloaded, and how much of it came, from 0 to 1.
    TafsirBook? downloading,
    @Default(0) double progress,

    /// The last download did not work.
    Failure? downloadFailure,

    /// The choice of [book] could not be saved.
    Failure? choiceFailure,
  }) = _TafsirState;
}
