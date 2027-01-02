import 'package:flutter/services.dart';

/// Loads a font that is not in pubspec.yaml. Flutter keeps it until the app closes.
Future<void> loadFont(AssetBundle bundle, String family, String asset) async {
  final font = await bundle.load(asset);
  await (FontLoader(family)..addFont(Future.value(font))).load();
}
