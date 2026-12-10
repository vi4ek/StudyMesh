import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // Stitch StudyMesh design tokens.
  static const Color indigoPrimary = Color(0xFF251F4A);
  static const Color indigoContainer = Color(0xFF3B3561);
  static const Color tealSecondary = Color(0xFF006A61);
  static const Color mintPill = Color(0xFF86F2E4);
  static const Color mintPillText = Color(0xFF006A66);
  static const Color lightCanvas = Color(0xFFF7F9FB);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBubbleIncoming = Color(0xFFECEEF0);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: indigoPrimary,
      brightness: Brightness.light,
      primary: indigoPrimary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFE5DEFF),
      onPrimaryContainer: indigoPrimary,
      secondary: tealSecondary,
      onSecondary: Colors.white,
      secondaryContainer: mintPill,
      onSecondaryContainer: mintPillText,
      surface: lightCanvas,
      onSurface: const Color(0xFF191C1E),
      onSurfaceVariant: const Color(0xFF48464E),
      outlineVariant: const Color(0xFFC9C5CF),
    );

    return _buildTheme(colorScheme, isDark: false);
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: indigoPrimary,
      brightness: Brightness.dark,
      secondary: const Color(0xFF6BD8CB),
      secondaryContainer: const Color(0xFF005049),
      onSecondaryContainer: const Color(0xFF89F5E7),
    );

    return _buildTheme(colorScheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, {required bool isDark}) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF0F131A) : lightCanvas,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isDark ? const Color(0xFF0F131A) : lightCanvas,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF171C26) : lightCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.secondary, width: 1.5),
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF171C26) : lightCard,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
