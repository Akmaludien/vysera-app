import 'accent_color_settings_model.dart';
import 'language_settings_model.dart';
import 'theme_settings_model.dart';

/// Supported BYO provider presets. Values are configuration-only and are not
/// connected to the AI Runtime by the Settings module.
enum AiProviderPreset {
  openAi('OpenAI-compatible', 'https://api.openai.com/v1'),
  anthropic('Anthropic', 'https://api.anthropic.com'),
  local('Local / Self-hosted', 'http://localhost:11434/v1'),
  custom('Custom provider', '');

  final String label;
  final String defaultBaseUrl;

  const AiProviderPreset(this.label, this.defaultBaseUrl);
}

class AiProviderSettingsModel {
  final AiProviderPreset provider;
  final String baseUrl;
  final String apiKey;
  final bool isEnabled;

  const AiProviderSettingsModel({
    this.provider = AiProviderPreset.openAi,
    this.baseUrl = 'https://api.openai.com/v1',
    this.apiKey = '',
    this.isEnabled = false,
  });

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  String get maskedApiKey {
    if (!hasApiKey) return 'Belum dikonfigurasi';
    if (apiKey.length <= 8) return '••••••••';
    return '${apiKey.substring(0, 3)}••••${apiKey.substring(apiKey.length - 4)}';
  }

  AiProviderSettingsModel copyWith({
    AiProviderPreset? provider,
    String? baseUrl,
    String? apiKey,
    bool? isEnabled,
  }) {
    return AiProviderSettingsModel(
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}

/// Feature-level configuration that augments the backward-compatible
/// [SettingsEntity] contract without changing core APIs or storage schemas.
class SettingsConfigurationModel {
  final ThemeSettingsModel theme;
  final AccentColorSettingsModel accentColor;
  final LanguageSettingsModel language;
  final AiProviderSettingsModel aiProvider;
  final bool pluginAutoUpdates;
  final bool analyticsEnabled;
  final bool crashReportsEnabled;
  final bool localHistoryEnabled;
  final bool compactDensity;

  const SettingsConfigurationModel({
    this.theme = const ThemeSettingsModel(),
    this.accentColor = const AccentColorSettingsModel(),
    this.language = const LanguageSettingsModel(),
    this.aiProvider = const AiProviderSettingsModel(),
    this.pluginAutoUpdates = false,
    this.analyticsEnabled = false,
    this.crashReportsEnabled = false,
    this.localHistoryEnabled = true,
    this.compactDensity = false,
  });

  SettingsConfigurationModel copyWith({
    ThemeSettingsModel? theme,
    AccentColorSettingsModel? accentColor,
    LanguageSettingsModel? language,
    AiProviderSettingsModel? aiProvider,
    bool? pluginAutoUpdates,
    bool? analyticsEnabled,
    bool? crashReportsEnabled,
    bool? localHistoryEnabled,
    bool? compactDensity,
  }) {
    return SettingsConfigurationModel(
      theme: theme ?? this.theme,
      accentColor: accentColor ?? this.accentColor,
      language: language ?? this.language,
      aiProvider: aiProvider ?? this.aiProvider,
      pluginAutoUpdates: pluginAutoUpdates ?? this.pluginAutoUpdates,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      crashReportsEnabled: crashReportsEnabled ?? this.crashReportsEnabled,
      localHistoryEnabled: localHistoryEnabled ?? this.localHistoryEnabled,
      compactDensity: compactDensity ?? this.compactDensity,
    );
  }
}
