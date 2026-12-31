import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

part 'widget_settings.freezed.dart';

enum WidgetKind {
  full,
  ring,
  pill,
  list,
  ayah,
  dhikr;

  /// The list has no large name, and an ayah or a dhikr is always in Amiri.
  bool get hasFont => this != list && !_isText;

  /// Sunrise and Duha belong to the prayer widgets.
  bool get hasExtraTimes => !_isText;

  bool get _isText => this == ayah || this == dhikr;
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

    /// Off until chosen, unlike the elements.
    required Set<ExtraTime> extraTimes,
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

  WidgetSettings toggleExtraTime(ExtraTime extra) => copyWith(
    extraTimes: extraTimes.contains(extra)
        ? extraTimes.difference({extra})
        : {...extraTimes, extra},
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
