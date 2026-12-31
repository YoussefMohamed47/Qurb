import 'package:qurb/core/native/native_call.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';

T _byName<T extends Enum>(List<T> values, Object? name) =>
    values.byName((name! as String).toLowerCase());

PlacedWidget widgetFromMap(Map<Object?, Object?> map) => PlacedWidget(
  id: map['id']! as int,
  kind: _byName(WidgetKind.values, map['kind']),
  elements: [
    for (final name in map['elements']! as List<Object?>)
      _byName(WidgetElement.values, name),
  ],
  settings: settingsFromMap(map['settings']! as Map<Object?, Object?>),
);

/// Every value is text, the same as in `WidgetSettings.kt`.
WidgetSettings settingsFromMap(Map<Object?, Object?> map) {
  String text(String key) => map[key]! as String;
  Set<T> names<T extends Enum>(String key, List<T> values) => {
    if (text(key).isNotEmpty)
      for (final name in text(key).split(',')) _byName(values, name),
  };
  final background = text('backgroundColor');
  return WidgetSettings(
    style: _byName(WidgetStyle.values, map['style']),
    font: _byName(WidgetFont.values, map['font']),
    fontPercent: int.parse(text('fontPercent')),
    textColor: int.parse(text('textColor')).toUnsigned(32),
    backgroundColor: background.isEmpty
        ? null
        : int.parse(background).toUnsigned(32),
    transparency: int.parse(text('transparency')),
    cornerRadius: int.parse(text('cornerRadius')),
    hidden: names('hidden', WidgetElement.values),
    extraTimes: names('extraTimes', ExtraTime.values),
  );
}

/// Kotlin colours are signed.
Map<String, String> settingsToMap(WidgetSettings settings) => {
  'style': nativeName(settings.style),
  'font': nativeName(settings.font),
  'fontPercent': '${settings.fontPercent}',
  'textColor': '${settings.textColor.toSigned(32)}',
  'backgroundColor': '${settings.backgroundColor?.toSigned(32) ?? ''}',
  'transparency': '${settings.transparency}',
  'cornerRadius': '${settings.cornerRadius}',
  'hidden': settings.hidden.map(nativeName).join(','),
  'extraTimes': settings.extraTimes.map(nativeName).join(','),
};
