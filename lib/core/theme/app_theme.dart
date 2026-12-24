import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color inkPrimary = Color(0xFF111111);
  static const Color inkSecondary = Color(0xFF525252);
  static const Color surfaceBackground = Color(0xFFFAFAFA);
  static const Color cardBorder = Color(0xFFE5E5E5);
  static const Color imageSurface = Color(0xFFF4F4F5);
  static const Color discountBadge = Color(0xFF111111);
  static const Color ratingStar = Color(0xFF111111);
  static const Color inStock = Color(0xFF111111);
  static const Color lowStock = Color(0xFF525252);
  static const Color outOfStock = Color(0xFF737373);

  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: inkPrimary,
      onPrimary: Colors.white,
      primaryContainer: imageSurface,
      onPrimaryContainer: inkPrimary,
      secondary: Color(0xFF404040),
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: inkPrimary,
      onSurfaceVariant: inkSecondary,
      outline: Color(0xFFA3A3A3),
      error: inkPrimary,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: inkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: inkPrimary,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: inkPrimary,
          foregroundColor: Colors.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: inkPrimary,
          side: const BorderSide(color: inkPrimary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: imageSurface,
        hintStyle: const TextStyle(
          color: Color(0xFF737373),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: inkPrimary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: inkPrimary,
        checkmarkColor: Colors.white,
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: inkPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        side: const BorderSide(color: cardBorder),
      ),
    );
  }
}
