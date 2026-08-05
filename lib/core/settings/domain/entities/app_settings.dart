import '../../../domain/entities/settings_entity.dart';
import 'ai_provider_config.dart';

/// Extended application settings used by the Settings Core.
///
/// Keeps the existing [SettingsEntity] fields intact (backward compatible)
/// and adds optional, null-safe extensions for AI provider configuration
/// and advanced preferences. Fields that were never set fall back to the
/// legacy [SettingsEntity] defaults.
class AppSettings {
  final SettingsEntity base;

  /// Per-provider AI configuration keyed by provider identifier.
  final List<AIProviderConfig> aiProviders;

  /// Whether AI features are enabled at all.
  final bool aiEnabled;

  /// Custom user-provided base URL override (legacy BYO Base URL).
  final String? customBaseUrl;

  /// Reduce motion / animations.
  final bool reduceMotion;

  /// Enable haptics.
  final bool hapticsEnabled;

  /// Compact density mode.
  final bool compactMode;

  /// Whether telemetry/analytics collection is enabled.
  final bool telemetryEnabled;

  const AppSettings({
    required this.base,
    this.aiProviders = const [],
    this.aiEnabled = true,
    this.customBaseUrl,
    this.reduceMotion = false,
    this.hapticsEnabled = true,
    this.compactMode = false,
    this.telemetryEnabled = true,
  });

  String get id => base.id;

  String get theme => base.theme;

  String get language => base.language;

  bool get notificationsEnabled => base.notificationsEnabled;

  bool get soundEnabled => base.soundEnabled;

  bool get aiAutoSuggestions => base.aiAutoSuggestions;

  String? get defaultSpaceId => base.defaultSpaceId;

  int get autoSaveInterval => base.autoSaveInterval;

  DateTime get createdAt => base.createdAt;

  DateTime get updatedAt => base.updatedAt;

  /// Convenience lookup of a provider config by identifier.
  AIProviderConfig? providerConfig(String provider) {
    for (final c in aiProviders) {
      if (c.provider == provider) return c;
    }
    return null;
  }

  /// The provider marked as default, if any.
  AIProviderConfig? get defaultProvider {
    for (final c in aiProviders) {
      if (c.isDefault) return c;
    }
    return null;
  }

  AppSettings copyWith({
    SettingsEntity? base,
    List<AIProviderConfig>? aiProviders,
    bool? aiEnabled,
    String? customBaseUrl,
    bool? reduceMotion,
    bool? hapticsEnabled,
    bool? compactMode,
    bool? telemetryEnabled,
  }) {
    return AppSettings(
      base: base ?? this.base,
      aiProviders: aiProviders ?? this.aiProviders,
      aiEnabled: aiEnabled ?? this.aiEnabled,
      customBaseUrl: customBaseUrl ?? this.customBaseUrl,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      compactMode: compactMode ?? this.compactMode,
      telemetryEnabled: telemetryEnabled ?? this.telemetryEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        ...base.toJson(),
        'aiProviders': aiProviders.map((e) => e.toJson()).toList(),
        'aiEnabled': aiEnabled,
        'customBaseUrl': customBaseUrl,
        'reduceMotion': reduceMotion,
        'hapticsEnabled': hapticsEnabled,
        'compactMode': compactMode,
        'telemetryEnabled': telemetryEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final base = SettingsEntity.fromJson(json);
    final rawProviders = json['aiProviders'] as List<dynamic>? ?? const [];
    return AppSettings(
      base: base,
      aiProviders: rawProviders
          .whereType<Map<String, dynamic>>()
          .map(AIProviderConfig.fromJson)
          .toList(),
      aiEnabled: json['aiEnabled'] as bool? ?? true,
      customBaseUrl: json['customBaseUrl'] as String?,
      reduceMotion: json['reduceMotion'] as bool? ?? false,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      compactMode: json['compactMode'] as bool? ?? false,
      telemetryEnabled: json['telemetryEnabled'] as bool? ?? true,
    );
  }
}
