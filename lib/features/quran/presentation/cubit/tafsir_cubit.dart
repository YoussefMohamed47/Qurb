import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/tafsir.dart';
import 'package:qurb/features/quran/domain/tafsir_use_cases.dart';
import 'package:qurb/features/quran/presentation/cubit/tafsir_state.dart';

/// The chosen tafsir, what it says about the open ayat, and the downloads. It lives as long as the app, so a
/// download goes on when the Mushaf is closed.
class TafsirCubit extends Cubit<TafsirState> {
  TafsirCubit({
    required this._getReadings,
    required this._getInstalled,
    required this._download,
    required this._getChosen,
    required this._setChosen,
    required this._share,
  }) : super(const TafsirState());

  final GetTafsirUseCase _getReadings;
  final GetInstalledTafsirsUseCase _getInstalled;
  final DownloadTafsirUseCase _download;
  final GetChosenTafsirUseCase _getChosen;
  final SetChosenTafsirUseCase _setChosen;
  final ShareTafsirUseCase _share;
  Set<AyahRef> _ayat = {};

  Future<void> open(Set<AyahRef> ayat) async {
    _ayat = ayat;
    emit(state.copyWith(readings: null, failure: null));
    final (installed, chosen) = await (_getInstalled(), _getChosen()).wait;
    final books = installed.getOrElse(() => {TafsirBook.muyassar});
    final book = chosen.getOrElse(() => state.book);
    emit(
      state.copyWith(
        installed: books,
        book: books.contains(book) ? book : TafsirBook.muyassar,
      ),
    );
    await read();
  }

  /// Reads the open ayat in the chosen book, also to try again.
  Future<void> read() async {
    final (book, ayat) = (state.book, _ayat);
    emit(state.copyWith(readings: null, failure: null));
    final result = await _getReadings(book, ayat);
    // Another book or other ayat were opened meanwhile.
    if (book != state.book || ayat != _ayat) return;
    emit(
      result.fold(
        (failure) => state.copyWith(failure: failure),
        (readings) => state.copyWith(readings: readings),
      ),
    );
  }

  /// Shows [book], and downloads it first when it is not on the phone. One download at a time.
  Future<void> choose(TafsirBook book) async {
    if (!state.installed.contains(book)) {
      final before = state.book;
      if (state.downloading != null || !await _fetch(book)) return;
      // The user went on to another book while this one came.
      if (state.book != before) return;
    }
    emit(
      state.copyWith(book: book, downloadFailure: null, choiceFailure: null),
    );
    final (_, saved) = await (read(), _setChosen(book)).wait;
    saved.fold(
      (failure) => emit(state.copyWith(choiceFailure: failure)),
      (_) {},
    );
  }

  /// For a downloaded book whose files cannot be read any more.
  Future<void> downloadAgain() async {
    if (state.downloading != null) return;
    final book = state.book;
    if (await _fetch(book) && state.book == book) await read();
  }

  Future<bool> _fetch(TafsirBook book) async {
    emit(state.copyWith(downloading: book, progress: 0, downloadFailure: null));
    final result = await _download(
      book,
      onProgress: (progress) {
        // Every hundredth is enough for the eye. At 1 the book is being prepared.
        if (progress >= 1 || progress - state.progress >= .01) {
          emit(state.copyWith(progress: progress));
        }
      },
    );
    emit(
      result.fold(
        (Failure failure) =>
            state.copyWith(downloading: null, downloadFailure: failure),
        (_) => state.copyWith(
          downloading: null,
          installed: {...state.installed, book},
        ),
      ),
    );
    return result.isRight();
  }

  /// False when the phone could not open its list of apps.
  Future<bool> share(String text) async => (await _share(text)).isRight();
}
