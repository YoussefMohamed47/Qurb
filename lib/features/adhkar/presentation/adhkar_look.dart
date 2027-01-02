import 'package:flutter/painting.dart';
import 'package:qurb/core/theme/app_theme.dart';
import 'package:qurb/features/adhkar/domain/adhkar_book.dart';

extension OccasionLook on Occasion {
  String get title => switch (this) {
    Occasion.afterPrayer => 'أذكار بعد الصلاة',
    Occasion.morning => 'الصباح',
    Occasion.evening => 'المساء',
    Occasion.sleep => 'النوم',
    Occasion.waking => 'الاستيقاظ',
  };

  String get time => switch (this) {
    Occasion.afterPrayer => 'بعد السلام من الصلاة',
    Occasion.morning => 'بعد الفجر',
    Occasion.evening => 'بعد العصر',
    Occasion.sleep => 'قبل النوم',
    Occasion.waking => 'أول اليوم',
  };

  /// Null takes the colour of the next prayer, as the rest of the app.
  Color? get color => switch (this) {
    Occasion.afterPrayer => null,
    Occasion.morning => AppColors.morning,
    Occasion.evening => AppColors.evening,
    Occasion.sleep => AppColors.night,
    Occasion.waking => AppColors.dawn,
  };

  Color get textColor =>
      this == Occasion.morning ? AppColors.onMorning : AppColors.onDark;
}

extension ReadingLook on Reading {
  /// The book has one title for the morning and the evening.
  String get title => switch (occasion) {
    Occasion.morning => 'أذكار الصباح',
    Occasion.evening => 'أذكار المساء',
    Occasion.sleep => 'أذكار النوم',
    Occasion.waking => 'أذكار الاستيقاظ',
    Occasion.afterPrayer => 'أذكار بعد الصلاة',
    null => chapter.title,
  };
}

extension GradingLook on Grading {
  String get arabicText => switch (this) {
    Grading.sahihayn => 'من صحيح البخاري أو صحيح مسلم',
    Grading.graded => 'مذكورة في الحاشية',
    Grading.dorar => 'حكم الألباني، من موقع الدرر السنية',
    Grading.listed => 'الحاشية بتشير لكتاب «صحيح…» من غير نص على الدرجة',
    Grading.none => 'الكتاب ماذكرش درجة',
  };
}
