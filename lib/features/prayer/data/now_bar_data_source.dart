import 'dart:async';

import 'package:flutter/services.dart';

/// Talks to `NowBarChannel.kt`.
class NowBarDataSource {
  NowBarDataSource([this._channel = const MethodChannel('qurb/now_bar')]) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') _changes.add(null);
    });
  }

  final MethodChannel _channel;
  final _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  Future<Map<Object?, Object?>> getStatus() async =>
      (await _channel.invokeMethod<Map<Object?, Object?>>('getStatus'))!;

  Future<T?> call<T>(String method, [Object? arguments]) =>
      _channel.invokeMethod<T>(method, arguments);
}
