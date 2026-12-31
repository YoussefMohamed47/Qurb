import 'package:flutter/painting.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';
import 'package:qurb/features/prayer/presentation/prayer_look.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';

extension WidgetKindLook on WidgetKind {
  String get title => switch (this) {
    WidgetKind.full => 'مواقيت الصلاة',
    WidgetKind.ring => 'الدايرة',
    WidgetKind.pill => 'الشريط',
    WidgetKind.list => 'القايمة',
    WidgetKind.ayah => 'آية',
    WidgetKind.dhikr => 'ذكر',
  };
}

extension WidgetStyleLook on WidgetStyle {
  String get title => switch (this) {
    WidgetStyle.sky => 'سماء',
    WidgetStyle.glass => 'زجاج',
    WidgetStyle.color => 'لون واحد',
    WidgetStyle.text => 'كلام بس',
  };
}

extension WidgetFontLook on WidgetFont {
  String get title => switch (this) {
    WidgetFont.amiri => 'أميري',
    WidgetFont.plex => 'بلكس',
  };

  String get family => switch (this) {
    WidgetFont.amiri => AppFonts.display,
    WidgetFont.plex => AppFonts.body,
  };
}

extension WidgetElementLook on WidgetElement {
  String get title => switch (this) {
    WidgetElement.name => 'اسم الصلاة',
    WidgetElement.countdown => 'العدّاد',
    WidgetElement.area => 'المكان',
    WidgetElement.time => 'وقت الأذان',
    WidgetElement.prayers => 'الخمس صلوات',
    WidgetElement.bars => 'الشرايط',
    WidgetElement.day => 'اليوم',
    WidgetElement.gregorian => 'التاريخ الميلادي',
    WidgetElement.hijri => 'التاريخ الهجري',
  };
}

/// The colours offered for the text and the background.
final widgetColors = <(String, Color)>[
  ('أبيض', const Color(0xFFFFFFFF)),
  ('أسود', AppColors.ink),
  ('دهبي', AppColors.sun),
  for (final prayer in Prayer.values)
    ('لون ${prayer.arabicName}', prayer.color),
];
