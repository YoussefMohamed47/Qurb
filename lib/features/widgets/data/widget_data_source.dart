import 'package:flutter/services.dart';

/// Talks to `WidgetChannel.kt`.
class WidgetDataSource {
  WidgetDataSource([this._channel = const MethodChannel('qurb/widgets')]);

  final MethodChannel _channel;

  Future<List<Object?>> getWidgets() async =>
      (await _channel.invokeMethod<List<Object?>>('getWidgets'))!;

  Future<Uint8List?> getPicture(int id, Map<String, String> settings) =>
      _channel.invokeMethod<Uint8List>('getPicture', {
        'id': id,
        'settings': settings,
      });

  Future<void> save(int id, Map<String, String> settings) =>
      _channel.invokeMethod<void>('save', {'id': id, 'settings': settings});
}
