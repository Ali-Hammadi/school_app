import 'package:flutter/material.dart';
import 'package:tfouki/core/utils/colors/app_colors.dart';

enum AppTheme {
  light("light"),
  dark("dark");

  const AppTheme(this.name);
  final String name;
}

final appThemeData = {
  AppTheme.light: ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBackground,
    cardColor: AppColors.lightCard,
    primaryColor: AppColors.lightPrimary,
    shadowColor: AppColors.shadowColorLight,

    // AppBar
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      toolbarHeight: 110,
      elevation: 0,
      backgroundColor: AppColors.lightBackground,
      foregroundColor: AppColors.lightPrimary,
      titleTextStyle: TextStyle(
        color: AppColors.lightPrimary,
        fontSize: 35,
        fontWeight: FontWeight.bold,
        fontFamily: 'ReemKuffi',
      ),
    ),

    colorScheme: const ColorScheme.light(
      primary: AppColors.lightPrimary,
      secondary: AppColors.lightAccent,
      surface: AppColors.lightBackground,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
    ),

    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.lightPrimaryText,
      ),
      bodyLarge: TextStyle(color: AppColors.lightPrimaryText),
      bodyMedium: TextStyle(color: AppColors.lightSecondaryText),
      titleMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppColors.lightPrimaryText,
      ),
    ),

    // Icon theme
    iconTheme: const IconThemeData(color: AppColors.lightPrimary),

    // Divider
    dividerColor: AppColors.lightBorder,

    // InputDecorationTheme:(CustomTextField يستفيد منها)
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightCard,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      hintStyle: TextStyle(color: AppColors.lightSecondaryText),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.lightPrimary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    // OutlinedButtonTheme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.lightPrimary,
        side: const BorderSide(color: AppColors.lightPrimary, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
    ),

    cardTheme: const CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  ),

  AppTheme.dark: ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.nightBackground,
    cardColor: AppColors.nightCard,
    primaryColor: AppColors.nightPrimary,
    shadowColor: AppColors.shadowColorDark,

    // AppBar
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      toolbarHeight: 110,
      elevation: 0,
      backgroundColor: AppColors.nightBackground,
      foregroundColor: AppColors.nightPrimaryLight,
      titleTextStyle: TextStyle(
        fontSize: 35,
        fontWeight: FontWeight.bold,
        fontFamily: 'ReemKuffi',
        color: AppColors.nightPrimaryLight,
      ),
    ),

    // Color scheme
    colorScheme: const ColorScheme.dark(
      primary: AppColors.nightPrimary,
      secondary: AppColors.nightAccent,
      surface: AppColors.nightBackground,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
    ),

    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.nightPrimaryText,
      ),
      bodyLarge: TextStyle(color: AppColors.nightPrimaryText),
      bodyMedium: TextStyle(color: AppColors.nightSecondaryText),
      titleMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        fontFamily: 'ReemKufi-VariableFont_wght',
      ),
    ),

    // Icon theme
    iconTheme: const IconThemeData(color: AppColors.nightPrimary),

    // Divider
    dividerColor: AppColors.nightBorder,

    // InputDecorationTheme for dark theme
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.nightCard,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      hintStyle: TextStyle(color: AppColors.nightSecondaryText),
    ),

    // Elevated button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.nightPrimary,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    // OutlinedButtonTheme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.nightPrimaryLight,
        side: const BorderSide(color: AppColors.nightPrimaryLight, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 10),
      ),
    ),

    // Card theme
    cardTheme: const CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  ),
};
