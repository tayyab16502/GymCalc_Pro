import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData getTheme(String themeMode) {
    switch (themeMode) {
      case 'Light':
        return lightTheme;
      case 'AMOLED':
        return amoledTheme;
      case 'Dark':
      default:
        return darkTheme;
    }
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.darkBackground,
      primaryColor: AppColors.primary,
      cardColor: AppColors.darkSurface,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        surface: AppColors.darkSurface,
      ),
      fontFamily: 'Poppins',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.darkText),
        bodyMedium: TextStyle(color: AppColors.darkTextSecondary),
        headlineLarge: TextStyle(color: AppColors.darkText, fontWeight: FontWeight.bold),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.lightBackground,
      primaryColor: AppColors.primary,
      cardColor: AppColors.lightSurface,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        surface: AppColors.lightSurface,
      ),
      fontFamily: 'Poppins',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.lightText),
        bodyMedium: TextStyle(color: AppColors.lightTextSecondary),
        headlineLarge: TextStyle(color: AppColors.lightText, fontWeight: FontWeight.bold),
      ),
    );
  }

  static ThemeData get amoledTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.amoledBackground,
      primaryColor: AppColors.primary,
      cardColor: AppColors.amoledSurface,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        surface: AppColors.amoledSurface,
      ),
      fontFamily: 'Poppins',
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.amoledText),
        bodyMedium: TextStyle(color: AppColors.amoledTextSecondary),
        headlineLarge: TextStyle(color: AppColors.amoledText, fontWeight: FontWeight.bold),
      ),
    );
  }
}

extension ThemeExtension on BuildContext {
  Color get bg => Theme.of(this).scaffoldBackgroundColor;
  Color get surface => Theme.of(this).cardColor;
  Color get primary => Theme.of(this).primaryColor;
  Color get text => Theme.of(this).textTheme.bodyLarge!.color!;
  Color get textSecondary => Theme.of(this).textTheme.bodyMedium!.color!;
  Color get white => Colors.white;
}