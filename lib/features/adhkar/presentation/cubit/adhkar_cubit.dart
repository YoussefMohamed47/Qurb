import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/features/adhkar/domain/adhkar_use_cases.dart';
import 'package:qurb/features/adhkar/presentation/cubit/adhkar_state.dart';

/// The list of the chapters, with what was said today.
class AdhkarCubit extends Cubit<AdhkarState> {
  AdhkarCubit({required this._getBook, required this._getProgress})
    : super(const AdhkarState());

  final GetAdhkarBookUseCase _getBook;
  final GetAdhkarProgressUseCase _getProgress;

  Future<void> load() async {
    final (book, progress) = await (_getBook(), _getProgress()).wait;
    if (isClosed) return;
    emit(
      state.copyWith(
        book: book.fold((_) => state.book, (value) => value),
        progress: progress.fold((_) => state.progress, (value) => value),
        failure:
            book.fold((failure) => failure, (_) => null) ??
            progress.fold((failure) => failure, (_) => null),
      ),
    );
  }
}
