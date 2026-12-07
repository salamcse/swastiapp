import 'package:flutter/material.dart';

/// Mirrors the "Ayush Health brand tokens" + `.theme-admin` palette defined
/// in bdhealthplus_new's resources/css/app.css, so the mobile app reads as
/// the same product as the web admin panel instead of a generic Material app.
class AppColors {
  static const brand = Color(0xFFF0650E); // vivid orange — primary
  static const brandDark = Color(0xFF2B1608); // deep espresso-brown
  static const brandMid = Color(0xFFF6874A); // lighter orange — hover/containers
  static const brandLight = Color(0xFFFBD2AD); // soft peach
  static const cream = Color(0xFFFFF8F3); // warm light section background
  static const creamSoft = Color(0xFFFFFDFB);
  static const gold = Color(0xFFC97A1A); // warm amber accent
  static const goldSoft = Color(0xFFF3DAB0); // light amber
  static const teal = Color(0xFF1E8AAE); // secondary accent — charts/info badges
  static const tealDark = Color(0xFF123B33); // admin sidebar background
  static const sidebarForeground = Color(0xFFEAF4F0);
}

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: Brightness.light,
      primary: AppColors.brand,
      secondary: AppColors.teal,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(backgroundColor: AppColors.brand, foregroundColor: Colors.white),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.brand),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.brand, side: const BorderSide(color: AppColors.brand)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) =>
            states.contains(MaterialState.selected) ? AppColors.brand : null),
        trackColor: MaterialStateProperty.resolveWith((states) =>
            states.contains(MaterialState.selected) ? AppColors.brandLight : null),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      chipTheme: const ChipThemeData(
        selectedColor: AppColors.brand,
        labelStyle: TextStyle(color: AppColors.brandDark),
      ),
      tabBarTheme: const TabBarTheme(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.brand, width: 1.5)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.brand),
    );
  }
}
