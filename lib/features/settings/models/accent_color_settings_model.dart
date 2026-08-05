import 'package:flutter/material.dart';

/// Preset Accent Color options for Material 3 Personalization
enum VyseraAccentColorPreset {
  deepViolet(
    label: 'Deep Violet',
    primaryColor: Color(0xFF6750A4),
    secondaryColor: Color(0xFF625B71),
  ),
  oceanBlue(
    label: 'Ocean Blue',
    primaryColor: Color(0xFF0061A4),
    secondaryColor: Color(0xFF535F70),
  ),
  emeraldGreen(
    label: 'Emerald Green',
    primaryColor: Color(0xFF006E4C),
    secondaryColor: Color(0xFF4C6358),
  ),
  sunsetAmber(
    label: 'Sunset Amber',
    primaryColor: Color(0xFF825500),
    secondaryColor: Color(0xFF6F5B40),
  ),
  rosePink(
    label: 'Rose Pink',
    primaryColor: Color(0xFF984061),
    secondaryColor: Color(0xFF755662),
  ),
  custom(
    label: 'Kustom (Kustom HSL)',
    primaryColor: Color(0xFF6750A4),
    secondaryColor: Color(0xFF625B71),
  );

  final String label;
  final Color primaryColor;
  final Color secondaryColor;

  const VyseraAccentColorPreset({
    required this.label,
    required this.primaryColor,
    required this.secondaryColor,
  });
}

/// Independent Model for Accent Color Customization
class AccentColorSettingsModel {
  final VyseraAccentColorPreset selectedPreset;
  final int? customPrimaryColorValue;

  const AccentColorSettingsModel({
    this.selectedPreset = VyseraAccentColorPreset.deepViolet,
    this.customPrimaryColorValue,
  });

  Color get activePrimaryColor {
    if (selectedPreset == VyseraAccentColorPreset.custom &&
        customPrimaryColorValue != null) {
      return Color(customPrimaryColorValue!);
    }
    return selectedPreset.primaryColor;
  }

  AccentColorSettingsModel copyWith({
    VyseraAccentColorPreset? selectedPreset,
    int? customPrimaryColorValue,
  }) {
    return AccentColorSettingsModel(
      selectedPreset: selectedPreset ?? this.selectedPreset,
      customPrimaryColorValue:
          customPrimaryColorValue ?? this.customPrimaryColorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'selectedPreset': selectedPreset.name,
        'customPrimaryColorValue': customPrimaryColorValue,
      };

  factory AccentColorSettingsModel.fromJson(Map<String, dynamic> json) {
    return AccentColorSettingsModel(
      selectedPreset: VyseraAccentColorPreset.values.firstWhere(
        (e) => e.name == json['selectedPreset'],
        orElse: () => VyseraAccentColorPreset.deepViolet,
      ),
      customPrimaryColorValue: json['customPrimaryColorValue'] as int?,
    );
  }
}
