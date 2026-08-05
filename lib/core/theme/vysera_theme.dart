/// Vysera Theme Configuration (Material 3) - Design System v1.0 LOCKED

library;
import 'package:flutter/material.dart';

import 'package:vysera/core/theme/tokens/colors.dart';
import 'package:vysera/core/theme/tokens/typography.dart';

class VyseraTheme {
  static const Color primary = ColorsFromAudit.primary;
  static const Color primaryContainer = ColorsFromAudit.primaryContainer;
  static const Color background = ColorsFromAudit.background;
  static const Color surface = ColorsFromAudit.surface;
  static const Color onSurface = ColorsFromAudit.onSurface;
  static const Color onBackground = ColorsFromAudit.onBackground;
  static const Color mutedText = ColorsFromAudit.mutedText;
  static const Color border = ColorsFromAudit.border;

  /// Light theme configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // Material 3 Color Scheme
      colorScheme: ColorScheme.light(
        primary: primary,
        primaryContainer: primaryContainer,
        surface: surface,
        onPrimary: Colors.white,
        onSurface: onSurface,
        onError: Colors.white,
      ),

      // Typography (from Design System v1.0)
      textTheme: TextTheme(
        displayLarge: TypographySpecs.displayLarge,
        displayMedium: TypographySpecs.displayMedium,
        headlineLarge: TypographySpecs.headlineLarge,
        bodyLarge: TypographySpecs.bodyLarge,
        labelSmall: TypographySpecs.labelSmall,
      ),

      // Component defaults
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
    );
  }
}
