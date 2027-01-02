import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/bookmark.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/quran_search.dart';

abstract class QuranRepository {
  Future<Either<Failure, Mushaf>> getMushaf();

  /// Makes the font of a page ready. Without it the words of the page cannot be drawn.
  Future<Either<Failure, Unit>> loadPageFont(int page);

  /// Where the user stopped, or null when no page was opened yet.
  Future<Either<Failure, AyahRef?>> getPlace();

  Future<Either<Failure, Unit>> savePlace(AyahRef ayah);

  /// Whether the page of the Mushaf is dark.
  Future<Either<Failure, bool>> isDark();

  Future<Either<Failure, Unit>> setDark(bool isDark);

  /// The newest first.
  Future<Either<Failure, List<Bookmark>>> getBookmarks();

  /// Gives back all the bookmarks, as [removeBookmark] does.
  Future<Either<Failure, List<Bookmark>>> saveBookmark(Bookmark bookmark);

  Future<Either<Failure, List<Bookmark>>> removeBookmark(AyahRef ayah);

  /// The text of the whole Quran, ready to search in.
  Future<Either<Failure, QuranSearch>> getSearch();

  /// Whether it is Friday, from its Fajr until its Dhuhr.
  Future<Either<Failure, bool>> isFridayMorning();

  /// Opens the phone's list of apps to share the picture of a page with, and a [text] under it.
  Future<Either<Failure, Unit>> sharePage(
    int page,
    Uint8List png, {
    String? text,
  });
}
