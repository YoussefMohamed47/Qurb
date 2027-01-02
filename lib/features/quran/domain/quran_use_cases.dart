import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/quran_repository.dart';
import 'package:qurb/features/quran/domain/quran_search.dart';
import 'package:qurb/features/quran/domain/wird_text.dart';

class GetMushafUseCase {
  const GetMushafUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, Mushaf>> call() => _repository.getMushaf();
}

class LoadPageFontUseCase {
  const LoadPageFontUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, Unit>> call(int page) =>
      _repository.loadPageFont(page);
}

class GetReadingPlaceUseCase {
  const GetReadingPlaceUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, AyahRef?>> call() => _repository.getPlace();
}

class SaveReadingPlaceUseCase {
  const SaveReadingPlaceUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, Unit>> call(AyahRef ayah) =>
      _repository.savePlace(ayah);
}

class GetMushafDarkUseCase {
  const GetMushafDarkUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, bool>> call() => _repository.isDark();
}

class SetMushafDarkUseCase {
  const SetMushafDarkUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, Unit>> call(bool isDark) =>
      _repository.setDark(isDark);
}

class SharePageUseCase {
  const SharePageUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, Unit>> call(int page, Uint8List png, {String? text}) =>
      _repository.sharePage(page, png, text: text);
}

class GetWirdTextUseCase {
  const GetWirdTextUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, String>> call(Mushaf mushaf, int page) async =>
      (await _repository.isFridayMorning()).map(
        (isFriday) => wirdText(mushaf, mushaf.page(page), withKahf: isFriday),
      );
}

class GetBookmarksUseCase {
  const GetBookmarksUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, List<Bookmark>>> call() => _repository.getBookmarks();
}

class SaveBookmarkUseCase {
  const SaveBookmarkUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, List<Bookmark>>> call(Bookmark bookmark) =>
      _repository.saveBookmark(bookmark);
}

class RemoveBookmarkUseCase {
  const RemoveBookmarkUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, List<Bookmark>>> call(AyahRef ayah) =>
      _repository.removeBookmark(ayah);
}

class SearchQuranUseCase {
  const SearchQuranUseCase(this._repository);
  final QuranRepository _repository;

  Future<Either<Failure, List<AyahMatch>>> call(String query) async =>
      (await _repository.getSearch()).map((search) => search.find(query));
}
