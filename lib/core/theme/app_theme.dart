import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF14202B);
  static const muted = Color(0xFF55636F);
  static const line = Color(0xFFDDE3E6);
  static const ground = Color(0xFFF6F8F8);
  static const sun = Color(0xFFFFD991);

  /// The sun and the moon of the painted sky, the same as in `res/values/sky.xml`.
  static const skySun = Color(0xFFFFE3A6);
  static const skyMoon = Color(0xFFFFF1D0);
  static const good = Color(0xFF1A6C9E);
  static const bad = Color(0xFF97304A);

  /// The cards of the adhkar, each with the sky of its time.
  static const morning = Color(0xFFF3C98B);
  static const onMorning = Color(0xFF3F2200);
  static const evening = Color(0xFF9E500D);
  static const night = Color(0xFF2B2A55);
  static const dawn = Color(0xFF1F4668);
  static const onDark = Color(0xFFFFFFFF);
}

abstract final class AppFonts {
  static const display = 'Amiri';
  static const body = 'IBMPlexSansArabic';
}

/// Padding for a scrolling page. An explicit padding replaces the one a list adds by itself, so the
/// phone's navigation bar has to be added back or it covers the last item.
EdgeInsets pagePadding(BuildContext context) =>
    const EdgeInsets.all(20) +
    EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom);

/// The whole app takes the colour of the next prayer.
ThemeData appTheme(Color accent) {
  final scheme = ColorScheme.fromSeed(seedColor: accent).copyWith(
    primary: accent,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outlineVariant: AppColors.line,
  );
  const buttonText = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: AppFonts.body,
    scaffoldBackgroundColor: AppColors.ground,
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      space: 1,
      thickness: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: accent,
      foregroundColor: Colors.white,
      titleTextStyle: const TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: buttonShape,
        side: BorderSide(color: accent, width: 1.5),
        textStyle: buttonText,
      ),
    ),
  );
}
