import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';
import 'package:qurb/features/adhkar/domain/adhkar_use_cases.dart';
import 'package:qurb/features/adhkar/presentation/cubit/reading_state.dart';

/// Counts the adhkar of one chapter. It opens at the first one that is not finished.
class ReadingCubit extends Cubit<ReadingState> {
  ReadingCubit({
    required this._saveProgress,
    required Reading reading,
    required Map<int, int> done,
  }) : super(ReadingState(reading: reading, done: done, index: 0)) {
    emit(state.copyWith(index: _nextUnfinished(from: 0) ?? 0));
  }

  final SaveAdhkarProgressUseCase _saveProgress;

  /// Counts the shown dhikr once. When it is finished, the next unfinished one shows.
  Future<void> count() async {
    if (state.remaining <= 0) return;
    final id = state.dhikr.id;
    emit(state.copyWith(done: {...state.done, id: (state.done[id] ?? 0) + 1}));
    if (state.remaining == 0) {
      emit(
        state.copyWith(
          index: _nextUnfinished(from: state.index) ?? state.index,
        ),
      );
    }
    await _save();
  }

  void next() {
    if (state.hasNext) emit(state.copyWith(index: state.index + 1));
  }

  void previous() {
    if (state.hasPrevious) emit(state.copyWith(index: state.index - 1));
  }

  Future<void> restart() async {
    emit(state.copyWith(done: const {}, index: 0));
    await _save();
  }

  /// Looks after [from] first, then at what was skipped before it.
  int? _nextUnfinished({required int from}) {
    final length = state.adhkar.length;
    for (var step = 0; step < length; step++) {
      final index = (from + step) % length;
      if (state.remainingOf(state.adhkar[index]) > 0) return index;
    }
    return null;
  }

  Future<void> _save() async {
    final result = await _saveProgress(state.reading.key, state.done);
    if (isClosed) return;
    emit(state.copyWith(isNotSaved: result.isLeft()));
  }
}
