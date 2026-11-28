import 'package:flutter/material.dart';

import 'shabbas_colors.dart';

/// App-wide [ThemeData] built from the Shabbas brand kit colour roles.
/// See Shabbas-Brand-Kit/07-colors and /08-fonts for the source values.
class ShabbasTheme {
  ShabbasTheme._();

  static const _headingFontFamily = 'Baloo2';
  static const _bodyFontFamily = 'Mukta';

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: ShabbasColors.navy,
      onPrimary: ShabbasColors.cream,
      secondary: ShabbasColors.orange,
      onSecondary: ShabbasColors.navy,
      tertiary: ShabbasColors.teal,
      onTertiary: ShabbasColors.cream,
      error: Color(0xFFB3261E),
      onError: ShabbasColors.white,
      surface: ShabbasColors.white,
      onSurface: ShabbasColors.navy,
      surfaceContainerHighest: ShabbasColors.butter,
      onSurfaceVariant: ShabbasColors.navy,
      outline: Color(0xFFE2D6B8),
    );

    final baseTextTheme = Typography.material2021(
      colorScheme: colorScheme,
    ).black.apply(bodyColor: ShabbasColors.navy, displayColor: ShabbasColors.navy);

    final textTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(fontFamily: _headingFontFamily, fontWeight: FontWeight.w800),
      displayMedium: baseTextTheme.displayMedium?.copyWith(fontFamily: _headingFontFamily, fontWeight: FontWeight.w800),
      displaySmall: baseTextTheme.displaySmall?.copyWith(fontFamily: _headingFontFamily, fontWeight: FontWeight.w800),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(fontFamily: _headingFontFamily, fontWeight: FontWeight.w800),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontFamily: _headingFontFamily, fontWeight: FontWeight.w800),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontFamily: _headingFontFamily, fontWeight: FontWeight.w800),
      titleLarge: baseTextTheme.titleLarge?.copyWith(fontFamily: _headingFontFamily, fontWeight: FontWeight.w800),
      titleMedium: baseTextTheme.titleMedium?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
      titleSmall: baseTextTheme.titleSmall?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
      bodySmall: baseTextTheme.bodySmall?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
      labelLarge: baseTextTheme.labelLarge?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
      labelMedium: baseTextTheme.labelMedium?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
      labelSmall: baseTextTheme.labelSmall?.copyWith(fontFamily: _bodyFontFamily, fontWeight: FontWeight.w700),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ShabbasColors.cream,
      canvasColor: ShabbasColors.cream,
      fontFamily: _bodyFontFamily,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: ShabbasColors.cream,
        foregroundColor: ShabbasColors.navy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ShabbasColors.navy, size: 24),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: ShabbasColors.navy),
        shape: const Border(bottom: BorderSide(color: Color(0xFFE2D6B8), width: 1)),
      ),
      cardTheme: const CardThemeData(
        color: ShabbasColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ShabbasColors.navy,
          foregroundColor: ShabbasColors.cream,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ShabbasColors.navy,
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ShabbasColors.amber,
        foregroundColor: ShabbasColors.navy,
      ),
      iconTheme: const IconThemeData(color: ShabbasColors.navy),
      dividerColor: const Color(0xFFE2D6B8),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: ShabbasColors.amber,
        linearTrackColor: ShabbasColors.butter,
        circularTrackColor: ShabbasColors.butter,
      ),
    );
  }
}
