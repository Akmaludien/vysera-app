import 'package:flutter/material.dart';

/// Supported Theme Modes for Vysera Personal AI Workspace
enum VyseraThemeMode {
  system,
  light,
  dark,
  pitchBlack;

  String get label {
    switch (this) {
      case VyseraThemeMode.system:
        return 'Sistem (Otomatis)';
      case VyseraThemeMode.light:
        return 'Terang (Light)';
      case VyseraThemeMode.dark:
        return 'Gelap (Dark)';
      case VyseraThemeMode.pitchBlack:
        return 'Hitam Pekat (OLED)';
    }
  }

  IconData get icon {
    switch (this) {
      case VyseraThemeMode.system:
        return Icons.brightness_auto;
      case VyseraThemeMode.light:
        return Icons.light_mode;
      case VyseraThemeMode.dark:
        return Icons.dark_mode;
      case VyseraThemeMode.pitchBlack:
        return Icons.contrast;
    }
  }
}

/// Independent Model for Theme Settings Configuration
class ThemeSettingsModel {
  final VyseraThemeMode mode;
  final bool useDynamicColor;
  final bool enableAnimations;
  final bool highContrast;

  const ThemeSettingsModel({
    this.mode = VyseraThemeMode.system,
    this.useDynamicColor = false,
    this.enableAnimations = true,
    this.highContrast = false,
  });

  ThemeSettingsModel copyWith({
    VyseraThemeMode? mode,
    bool? useDynamicColor,
    bool? enableAnimations,
    bool? highContrast,
  }) {
    return ThemeSettingsModel(
      mode: mode ?? this.mode,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      enableAnimations: enableAnimations ?? this.enableAnimations,
      highContrast: highContrast ?? this.highContrast,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'useDynamicColor': useDynamicColor,
        'enableAnimations': enableAnimations,
        'highContrast': highContrast,
      };

  factory ThemeSettingsModel.fromJson(Map<String, dynamic> json) {
    return ThemeSettingsModel(
      mode: VyseraThemeMode.values.firstWhere(
        (e) => e.name == json['mode'],
        orElse: () => VyseraThemeMode.system,
      ),
      useDynamicColor: json['useDynamicColor'] as bool? ?? false,
      enableAnimations: json['enableAnimations'] as bool? ?? true,
      highContrast: json['highContrast'] as bool? ?? false,
    );
  }
}
