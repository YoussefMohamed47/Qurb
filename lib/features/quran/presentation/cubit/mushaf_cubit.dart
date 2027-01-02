import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/core/error/failure.dart';
import 'package:qurb/features/quran/domain/mushaf.dart';
import 'package:qurb/features/quran/domain/quran_use_cases.dart';
import 'package:qurb/features/quran/presentation/cubit/mushaf_state.dart';

/// The Mushaf, the open page and the fonts around it.
class MushafCubit extends Cubit<MushafState> {
  MushafCubit({
    required this._getMushaf,
    required this._loadPageFont,
    required this._getPlace,
    required this._savePlace,
    required this._getDark,
    required this._setDark,
    required this._sharePage,
    required this._getWirdText,
  }) : super(const MushafState());

  final GetMushafUseCase _getMushaf;
  final LoadPageFontUseCase _loadPageFont;
  final GetReadingPlaceUseCase _getPlace;
  final SaveReadingPlaceUseCase _savePlace;
  final GetMushafDarkUseCase _getDark;
  final SetMushafDarkUseCase _setDark;
  final SharePageUseCase _sharePage;
  final GetWirdTextUseCase _getWirdText;

  Future<void> load() async {
    emit(state.copyWith(failure: null));
    final (mushaf, place, dark) = await (
      _getMushaf(),
      _getPlace(),
      _getDark(),
    ).wait;
    if (isClosed) return;
    dark.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (isDark) => emit(state.copyWith(isDark: isDark)),
    );
    emit(
      mushaf.fold(
        (failure) => state.copyWith(failure: failure),
        (mushaf) => place.fold(
          (failure) => state.copyWith(mushaf: mushaf, failure: failure),
          (ayah) {
            final page = ayah == null ? null : mushaf.pageOf(ayah);
            return state.copyWith(mushaf: mushaf, page: page, lastRead: page);
          },
        ),
      ),
    );
  }

  /// Shows a page and remembers it as the place where the user stopped. With [found], which gets another
  /// colour, the user only looks something up: the place stays until he turns the page and reads on.
  Future<void> open(int page, {AyahRef? found}) async {
    final mushaf = state.mushaf!;
    emit(state.copyWith(page: page, found: found, failure: null));
    if (found != null) return _loadFonts(mushaf, page);
    emit(state.copyWith(lastRead: page));
    final ayah = mushaf.page(page).firstAyah;
    await (_loadFonts(mushaf, page), _report(_savePlace(ayah))).wait;
  }

  Future<void> setDark(bool isDark) async {
    emit(state.copyWith(isDark: isDark, failure: null));
    await _report(_setDark(isDark));
  }

  /// Shares the picture of [page], alone or with the text of the wird. False when the phone could not.
  Future<bool> share(int page, Uint8List png, {required bool withText}) async {
    String? text;
    if (withText) {
      final wird = await _getWirdText(state.mushaf!, page);
      if (wird.isLeft()) return false;
      text = wird.getOrElse(() => '');
    }
    return (await _sharePage(page, png, text: text)).isRight();
  }

  /// Tries the fonts of a page again.
  Future<void> retry(MushafPage page) async {
    final fonts = state.fontsOf(page);
    emit(state.copyWith(broken: state.broken.difference(fonts)));
    for (final font in fonts) {
      await _loadFont(font);
    }
  }

  Future<void> _report(Future<Either<Failure, Unit>> saving) async {
    final result = await saving;
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(failure: failure)), (_) {});
  }

  /// The open page first, then its neighbours, so turning a page shows it at once.
  Future<void> _loadFonts(Mushaf mushaf, int page) async {
    final fonts = {
      ...state.fontsOf(mushaf.page(page)),
      for (final next in [page + 1, page - 1])
        if (next >= 1 && next <= mushaf.pages.length)
          ...state.fontsOf(mushaf.page(next)),
    };
    for (final font in fonts) {
      if (isClosed) return;
      if (!state.ready.contains(font)) await _loadFont(font);
    }
  }

  Future<void> _loadFont(int page) async {
    final result = await _loadPageFont(page);
    if (isClosed) return;
    emit(
      result.fold(
        (_) => state.copyWith(broken: {...state.broken, page}),
        (_) => state.copyWith(
          ready: {...state.ready, page},
          broken: state.broken.difference({page}),
        ),
      ),
    );
  }
}
