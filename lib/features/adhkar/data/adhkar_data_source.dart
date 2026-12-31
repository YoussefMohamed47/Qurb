import 'dart:async';

import 'package:flutter/services.dart';

/// The files inside the app, and the saved progress through `AdhkarChannel.kt`.
class AdhkarDataSource {
  AdhkarDataSource([
    this._channel = const MethodChannel('qurb/adhkar'),
    this._assets,
  ]) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'requested') _requests.add(null);
    });
  }

  final MethodChannel _channel;
  final AssetBundle? _assets;
  final _requests = StreamController<void>.broadcast();

  Stream<void> get requests => _requests.stream;

  /// The chapter that a notification asked for, once.
  Future<String?> takeRequest() => _channel.invokeMethod<String>('takeRequest');

  Future<String> readBook() => _read('assets/adhkar/hisn.json');

  /// The numbers of the reviewed chapters.
  Future<String> readReviewed() => _read('assets/adhkar/reviewed.json');

  Future<String> readQuran() => _read('assets/quran/quran-uthmani.txt');

  Future<Map<Object?, Object?>> getProgress() async =>
      (await _channel.invokeMethod<Map<Object?, Object?>>('getProgress'))!;

  Future<void> saveProgress(String key, Map<int, int> done) =>
      _channel.invokeMethod<void>('saveProgress', {'key': key, 'done': done});

  /// The bundle's own cache would keep these long texts for good.
  Future<String> _read(String path) =>
      (_assets ?? rootBundle).loadString(path, cache: false);
}
