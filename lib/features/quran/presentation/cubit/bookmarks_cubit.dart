import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/quran_use_cases.dart';

part 'bookmarks_cubit.freezed.dart';

@freezed
abstract class BookmarksState with _$BookmarksState {
  const factory BookmarksState({
    /// The newest first. Null until they were read.
    List<Bookmark>? bookmarks,

    /// The last reading or saving did not work.
    Failure? failure,
  }) = _BookmarksState;

  const BookmarksState._();

  BookmarkColor? colorOf(AyahRef ayah) =>
      bookmarks?.where((mark) => mark.ayah == ayah).firstOrNull?.color;
}

/// The coloured bookmarks. One for the whole app: the list and the page show the same.
class BookmarksCubit extends Cubit<BookmarksState> {
  BookmarksCubit({
    required this._getBookmarks,
    required this._saveBookmark,
    required this._removeBookmark,
  }) : super(const BookmarksState());

  final GetBookmarksUseCase _getBookmarks;
  final SaveBookmarkUseCase _saveBookmark;
  final RemoveBookmarkUseCase _removeBookmark;

  Future<void> load() async {
    emit(state.copyWith(failure: null));
    _show(await _getBookmarks());
  }

  /// Marks [ayah] with [color], in place of the colour it had.
  Future<void> mark(AyahRef ayah, BookmarkColor color) async {
    emit(state.copyWith(failure: null));
    _show(await _saveBookmark((ayah: ayah, color: color)));
  }

  Future<void> remove(AyahRef ayah) async {
    emit(state.copyWith(failure: null));
    _show(await _removeBookmark(ayah));
  }

  void _show(Either<Failure, List<Bookmark>> result) => emit(
    result.fold(
      (failure) => state.copyWith(failure: failure),
      (bookmarks) => state.copyWith(bookmarks: bookmarks),
    ),
  );
}
