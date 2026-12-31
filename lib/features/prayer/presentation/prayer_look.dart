import 'package:flutter/painting.dart';
import 'package:qurb/features/prayer/domain/now_bar_status.dart';

extension PrayerLook on Prayer {
  String get arabicName => switch (this) {
    Prayer.fajr => 'الفَجْر',
    Prayer.dhuhr => 'الظُّهْر',
    Prayer.asr => 'العَصْر',
    Prayer.maghrib => 'المَغْرِب',
    Prayer.isha => 'العِشاء',
  };

  /// The name on one day: Dhuhr of a Friday is الجمعة.
  String nameOn({required bool isJumuah}) => isJumuah ? 'الجُمُعة' : arabicName;

  Color get color => switch (this) {
    Prayer.fajr => const Color(0xFF1F4668),
    Prayer.dhuhr => const Color(0xFF1A6C9E),
    Prayer.asr => const Color(0xFF9E500D),
    Prayer.maghrib => const Color(0xFF97304A),
    Prayer.isha => const Color(0xFF2B2A55),
  };

  /// The painted sky: its colour, four rings from the outside in, and the ground. A copy of
  /// `res/values/sky.xml`, which the widgets use. A test keeps the two the same.
  List<Color> get sky => switch (this) {
    Prayer.fajr => const [
      Color(0xFF16324D),
      Color(0xFF1F4668),
      Color(0xFF32607F),
      Color(0xFF5F8399),
      Color(0xFFC99A80),
      Color(0xFF0F2438),
    ],
    Prayer.dhuhr => const [
      Color(0xFF155A86),
      Color(0xFF1A6C9E),
      Color(0xFF2A7DAE),
      Color(0xFF4794C0),
      Color(0xFF7DB8D6),
      Color(0xFF0E3F5F),
    ],
    Prayer.asr => const [
      Color(0xFF7F3E06),
      Color(0xFF93490A),
      Color(0xFFAD5C14),
      Color(0xFFCB7A2A),
      Color(0xFFEBA658),
      Color(0xFF4E2503),
    ],
    Prayer.maghrib => const [
      Color(0xFF5E1B33),
      Color(0xFF7A2540),
      Color(0xFF97304A),
      Color(0xFFBC4A48),
      Color(0xFFE98350),
      Color(0xFF3B0F20),
    ],
    Prayer.isha => const [
      Color(0xFF191839),
      Color(0xFF212047),
      Color(0xFF2B2A55),
      Color(0xFF3A386B),
      Color(0xFF514E84),
      Color(0xFF111029),
    ],
  };
}

extension ExtraTimeLook on ExtraTime {
  String get title => switch (this) {
    ExtraTime.sunrise => 'الشروق',
    ExtraTime.duha => 'الضحى',
  };
}

extension DatePartLook on DatePart {
  String get title => switch (this) {
    DatePart.day => 'اليوم',
    DatePart.gregorian => 'الميلادي',
    DatePart.hijri => 'الهجري',
  };
}

extension AccessLook on Access {
  String get title => switch (this) {
    Access.notifications => 'الإشعارات',
    Access.location => 'الموقع',
    Access.preciseLocation => 'الموقع الدقيق',
    Access.locationService => 'خدمة الموقع في الموبايل',
    Access.backgroundLocation => 'الموقع طول الوقت',
    Access.battery => 'استثناء من توفير البطارية',
  };

  String get reason => switch (this) {
    Access.notifications => 'من غيرها الـNow Bar مش هيظهر',
    Access.location => 'لحساب المواقيت، من غير GPS. اختار "دقيق"',
    Access.preciseLocation => 'من غيره اسم المنطقة ممكن يطلع غلط',
    Access.locationService => 'مقفولة دلوقتي من إعدادات الموبايل',
    Access.backgroundLocation =>
      'اختار "السماح طوال الوقت" عشان المواقيت تتحدث لو سافرت',
    Access.battery => 'عشان سامسونج مايقفلش التطبيق',
  };
}

String methodName(String method) => switch (method) {
  'EGYPTIAN' => 'الهيئة المصرية',
  'MUSLIM_WORLD_LEAGUE' => 'رابطة العالم الإسلامي',
  'KARACHI' => 'جامعة كراتشي',
  'UMM_AL_QURA' => 'أم القرى',
  'DUBAI' => 'دبي',
  'MOON_SIGHTING_COMMITTEE' => 'لجنة رؤية الهلال',
  'NORTH_AMERICA' => 'أمريكا الشمالية',
  'KUWAIT' => 'الكويت',
  'QATAR' => 'قطر',
  'SINGAPORE' => 'سنغافورة',
  'TURKEY' => 'تركيا',
  _ => method,
};
