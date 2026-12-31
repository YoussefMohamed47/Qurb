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

  Color get color => switch (this) {
    Prayer.fajr => const Color(0xFF1F4668),
    Prayer.dhuhr => const Color(0xFF1A6C9E),
    Prayer.asr => const Color(0xFF9E500D),
    Prayer.maghrib => const Color(0xFF97304A),
    Prayer.isha => const Color(0xFF2B2A55),
  };
}

extension AccessLook on Access {
  String get title => switch (this) {
    Access.notifications => 'الإشعارات',
    Access.location => 'الموقع التقريبي',
    Access.locationService => 'خدمة الموقع في الموبايل',
    Access.backgroundLocation => 'الموقع طول الوقت',
    Access.battery => 'استثناء من توفير البطارية',
  };

  String get reason => switch (this) {
    Access.notifications => 'من غيرها الـNow Bar مش هيظهر',
    Access.location => 'لحساب المواقيت، من غير GPS',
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
