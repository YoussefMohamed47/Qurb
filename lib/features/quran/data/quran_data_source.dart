import 'package:flutter/services.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/quran/data/load_font.dart';

/// The files of the Mushaf inside the app, and the saved place through `QuranChannel.kt`.
class QuranDataSource {
  QuranDataSource([
    this._channel = const MethodChannel('qurb/quran'),
    this._assets,
  ]);

  final MethodChannel _channel;
  final AssetBundle? _assets;

  AssetBundle get _bundle => _assets ?? rootBundle;

  /// The bundle's own cache would keep this long text for good.
  Future<String> readPages() =>
      _bundle.loadString('assets/mushaf/pages.json', cache: false);

  Future<void> loadPageFont(int page) =>
      loadFont(_bundle, AppFonts.mushafPage(page), 'assets/mushaf/p$page.ttf');

  Future<Map<Object?, Object?>?> getPlace() =>
      _channel.invokeMethod<Map<Object?, Object?>>('getPlace');

  Future<void> savePlace(int surah, int ayah) =>
      _channel.invokeMethod<void>('savePlace', {'surah': surah, 'ayah': ayah});

  Future<List<Object?>> getBookmarks() async =>
      (await _channel.invokeListMethod<Object?>('getBookmarks'))!;

  Future<List<Object?>> saveBookmark(int surah, int ayah, String color) async =>
      (await _channel.invokeListMethod<Object?>('saveBookmark', {
        'surah': surah,
        'ayah': ayah,
        'color': color,
      }))!;

  Future<List<Object?>> removeBookmark(int surah, int ayah) async =>
      (await _channel.invokeListMethod<Object?>('removeBookmark', {
        'surah': surah,
        'ayah': ayah,
      }))!;

  /// Every ayah of the Tanzil file: surah, ayah, text, and whether its text can be shown.
  Future<List<Object?>> getAyat() async =>
      (await _channel.invokeListMethod<Object?>('getAyat'))!;

  Future<bool> isDark() async => (await _channel.invokeMethod<bool>('isDark'))!;

  Future<void> setDark(bool isDark) =>
      _channel.invokeMethod<void>('setDark', isDark);

  Future<bool> isFridayMorning() async =>
      (await _channel.invokeMethod<bool>('isFridayMorning'))!;

  Future<void> sharePage(int page, Uint8List png, String? text) =>
      _channel.invokeMethod<void>('sharePage', {
        'page': page,
        'png': png,
        'text': text,
      });
}
