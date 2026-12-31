import 'dart:async';

import 'package:flutter/services.dart';

/// Talks to `AdhanChannel.kt`.
class AdhanDataSource {
  AdhanDataSource([this._channel = const MethodChannel('qurb/adhan')]) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'previewEnded') _previewEnded.add(null);
    });
  }

  final MethodChannel _channel;
  final _previewEnded = StreamController<void>.broadcast();

  Stream<void> get previewEnded => _previewEnded.stream;

  Future<Map<Object?, Object?>> getSettings() async =>
      (await _channel.invokeMethod<Map<Object?, Object?>>('getSettings'))!;

  Future<T?> call<T>(String method, [Object? arguments]) =>
      _channel.invokeMethod<T>(method, arguments);
}
