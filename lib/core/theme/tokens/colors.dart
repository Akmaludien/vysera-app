/// Canonical color values from Vysera Design System v1.0 (LOCKED)
/// All colors follow Material 3 semantic naming convention

library;
import 'package:flutter/material.dart';

class ColorsFromAudit {
  // Primary palette (canonical)
  static const Color primary = Color(0xFF4F46E5);        // Indigo-600
  static const Color primaryContainer = Color(0xFF3525CD); // Indigo-800

  // Neutral palette
  static const Color background = Color(0xFFFAF8FF);     // Cool neutral off-white
  static const Color surface = Color(0xFFFAF8FF);        // Matches background
  static const Color onSurface = Color(0xFF131B2E);      // Primary text color
  static const Color onBackground = Color(0xFF131B2E);   // Body text on background

  // Semantic colors
  static const Color mutedText = Color(0xFF64748B);      // Secondary text / placeholder
  static const Color border = Color(0xFFE2E8F0);         // Light gray borders

  // Container colors (M3 style)
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF2F3FF);
  static const Color surfaceContainerHigh = Color(0xFFE2E7FF);
  static const Color surfaceContainerHighest = Color(0xFFDAE2FD);

  // Error state
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onError = Color(0xFFFFFFFF);
}
