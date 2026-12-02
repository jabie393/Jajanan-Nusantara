import 'package:flutter/material.dart';

/// Centralized color palette matching the Jajanan Nusantara design system.
abstract final class AppColors {
  static const Color primary = Color(0xFF0B666A);
  static const Color primaryDark = Color(0xFF085457);
  static const Color primaryLight = Color(0xFFE6F2F2);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF5F7F8);
  static const Color accentGold = Color(0xFFE5C158);
  static const Color accentGoldWarm = Color(0xFFF2D479);
  static const Color textPrimary = Color(0xFF1E292E);
  static const Color textSecondary = Color(0xFF5D6A70);
  static const Color pillInactive = Color(0xFFB4BDC1);
  static const Color navInactive = Color(0xFF7A868C);
  static const Color borderLight = Color(0xFFE2E8EA);
  static const Color favoriteAccent = Color(0xFFD93B4B);
}

/// Application theme optimized for readability and low-range device performance.
abstract final class AppTheme {
  static ThemeData buildLightTheme() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accentGold,
      surface: AppColors.background,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.background,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12.5,
          height: 1.4,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primaryDark,
        contentTextStyle: const TextStyle(
          color: AppColors.background,
          fontSize: 13.5,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
