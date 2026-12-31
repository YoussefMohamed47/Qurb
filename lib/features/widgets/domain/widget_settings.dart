import 'package:freezed_annotation/freezed_annotation.dart';

part 'widget_settings.freezed.dart';

enum WidgetKind {
  full,
  ring,
  pill,
  list,
  ayah;

  /// The list has no large name, and an ayah is always in Amiri.
  bool get hasFont => this != list && this != ayah;
}

enum WidgetStyle { sky, glass, color, text }

enum WidgetFont { amiri, plex }

/// A part of a widget that can be hidden.
enum WidgetElement {
  name,
  countdown,
  area,
  time,
  prayers,
  bars,
  day,
  gregorian,
  hijri,
}

/// How one placed widget looks. Colours are 32-bit ARGB.
@freezed
abstract class WidgetSettings with _$WidgetSettings {
  const factory WidgetSettings({
    required WidgetStyle style,
    required WidgetFont font,
    required int fontPercent,
    required int textColor,

    /// Null for the colour of the prayer on screen.
    required int? backgroundColor,
    required int transparency,
    required int cornerRadius,
    required Set<WidgetElement> hidden,
  }) = _WidgetSettings;

  const WidgetSettings._();

  static const _glassTransparency = 66;

  /// Glass starts see-through and the others start solid.
  WidgetSettings withStyle(WidgetStyle style) => style == this.style
      ? this
      : copyWith(
          style: style,
          transparency: style == WidgetStyle.glass ? _glassTransparency : 0,
        );

  WidgetSettings toggle(WidgetElement element) => copyWith(
    hidden: hidden.contains(element)
        ? hidden.difference({element})
        : {...hidden, element},
  );

  bool get hasBackground => style != WidgetStyle.text;

  bool get hasBackgroundColor =>
      style == WidgetStyle.color || style == WidgetStyle.glass;
}

/// A widget on the phone's home or lock screen.
@freezed
abstract class PlacedWidget with _$PlacedWidget {
  const factory PlacedWidget({
    required int id,
    required WidgetKind kind,
    required List<WidgetElement> elements,
    required WidgetSettings settings,
  }) = _PlacedWidget;
}
