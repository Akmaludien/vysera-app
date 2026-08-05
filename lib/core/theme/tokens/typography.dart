/// Typography specifications from Vysera Design System v1.0 (LOCKED)
/// All values follow Material 3 guidelines with consistent scale

library;
import 'package:flutter/material.dart';

class TypographySpecs {
  // Page titles (Today, Spaces, Profile) - 32px / lh 40px / w 400 / lk -0.02em
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.02,
  );

  // Greeting headers - 28px / lh 36px / w 400
  static const TextStyle displayMedium = TextStyle(
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w400,
  );

  // Section headers - 20px / lh 28px / w 600
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w600,
  );

  // Body text & descriptions - 16px / lh 24px / w 400
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );

  // Labels, captions, metadata - 13px / lh 16px / w 500 / lk +0.05em
  static const TextStyle labelSmall = TextStyle(
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.05,
  );
}
