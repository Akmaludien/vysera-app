import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Vysera Design System v1.0 Theme Translation for Flutter Material 3
class AppTheme {
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryHover = Color(0xFF4338CA);
  static const Color primaryLight = Color(0xFFEEF2FF);
  
  static const Color backgroundLight = Color(0xFFFAF8FF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color onSurfaceLight = Color(0xFF131B2E);
  static const Color mutedLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color onSurfaceDark = Color(0xFFF8FAFC);
  static const Color borderDark = Color(0xFF334155);

  static const Color accentRose = Color(0xFFE11D48);
  static const Color accentEmerald = Color(0xFF059669);
  static const Color accentAmber = Color(0xFFD97706);
  static const Color accentTeal = Color(0xFF0D9488);

  static const double radiusBento = 24.0;
  static const double radiusPill = 9999.0;

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.interTextTheme();
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: accentTeal,
        surface: surfaceLight,
        error: accentRose,
        onPrimary: Colors.white,
        onSurface: onSurfaceLight,
      ),
      scaffoldBackgroundColor: backgroundLight,
      cardTheme: CardThemeData(
        color: surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusBento),
          side: const BorderSide(color: borderLight, width: 1),
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: GoogleFonts.outfit(
          color: onSurfaceLight,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: onSurfaceLight,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: accentTeal,
        surface: surfaceDark,
        error: accentRose,
        onPrimary: Colors.white,
        onSurface: onSurfaceDark,
      ),
      scaffoldBackgroundColor: backgroundDark,
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusBento),
          side: const BorderSide(color: borderDark, width: 1),
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: GoogleFonts.outfit(
          color: onSurfaceDark,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
    );
  }
}
