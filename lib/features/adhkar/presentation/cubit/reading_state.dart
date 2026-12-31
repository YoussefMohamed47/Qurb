import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';

part 'reading_state.freezed.dart';

@freezed
abstract class ReadingState with _$ReadingState {
  const factory ReadingState({
    required Reading reading,

    /// How often each dhikr was said, by its number.
    required Map<int, int> done,

    /// The place of the shown dhikr in the chapter.
    required int index,
    @Default(false) bool isNotSaved,
  }) = _ReadingState;

  const ReadingState._();

  List<Dhikr> get adhkar => reading.chapter.adhkar;

  Dhikr get dhikr => adhkar[index];

  bool get isFinished => reading.isFinished(done);

  int get remaining => remainingOf(dhikr);

  int remainingOf(Dhikr dhikr) => dhikr.count - (done[dhikr.id] ?? 0);

  bool get hasPrevious => index > 0;

  bool get hasNext => index < adhkar.length - 1;
}
