import 'package:flutter/material.dart';

/// Central place for the app's colors and theme.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B0B0D);
  static const Color surface = Color(0xFF0F0F12);
  static const Color accent = Color(0xFF2E6BE6);
  static const Color border = Color(0xFF2E6BE6);
  static const Color heading = Color(0xFFE8ECF4);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.accent,
        surface: AppColors.surface,
      ),
    );
  }
}
