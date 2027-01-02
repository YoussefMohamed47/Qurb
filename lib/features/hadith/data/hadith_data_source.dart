import 'dart:async';

import 'package:flutter/services.dart';

/// Talks to `HadithChannel.kt`.
class HadithDataSource {
  HadithDataSource([this._channel = const MethodChannel('qurb/hadith')]) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'requested') _requests.add(null);
    });
  }

  final MethodChannel _channel;
  final _requests = StreamController<void>.broadcast();

  Stream<void> get requests => _requests.stream;

  Future<Map<String, String>?> takeRequest() =>
      _channel.invokeMapMethod<String, String>('takeRequest');

  Future<void> share(String text) => _channel.invokeMethod<void>('share', text);
}
