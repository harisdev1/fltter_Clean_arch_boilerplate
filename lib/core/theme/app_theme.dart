import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const ink = Color(0xFF202034);
  static const violet = Color(0xFF5A42D6);
  static const background = Color(0xFFF8F7FC);
  static const line = Color(0xFFE5E2F0);
  static const muted = Color(0xFF625E75);
  static const tint = Color(0xFFF0EBFF);

  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(seedColor: violet).copyWith(
      primary: violet,
      onSurface: ink,
      onSurfaceVariant: muted,
      surface: Colors.white,
      outlineVariant: line,
      primaryContainer: tint,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -1.4,
        ),
        headlineSmall: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -.4,
        ),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: line),
        ),
      ),
      dividerColor: line,
    );
  }
}
