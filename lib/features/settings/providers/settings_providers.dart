import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings_configuration_model.dart';

class SubSettings {
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool aiAutoSuggestions;
  final int autoSaveInterval;

  const SubSettings({
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.aiAutoSuggestions = true,
    this.autoSaveInterval = 30,
  });
}

class SettingsState {
  final bool isDarkMode;
  final bool isAnalyticsEnabled;
  final String activeLanguage;
  final String themeMode;
  final String primaryColor;
  final String storagePath;
  final int autoSaveInterval;
  final String llmProvider;
  final String apiKey;
  final String llmModel;
  final bool isLoading;
  final String? error;
  final SettingsConfigurationModel configuration;

  const SettingsState({
    this.isDarkMode = true,
    this.isAnalyticsEnabled = false,
    this.activeLanguage = 'en',
    this.themeMode = 'system',
    this.primaryColor = 'indigo',
    this.storagePath = '/local/vysera',
    this.autoSaveInterval = 30,
    this.llmProvider = 'Ollama (Local)',
    this.apiKey = '',
    this.llmModel = 'llama3',
    this.isLoading = false,
    this.error,
    this.configuration = const SettingsConfigurationModel(),
  });

  SubSettings get settings => SubSettings(autoSaveInterval: autoSaveInterval);

  SettingsState copyWith({
    bool? isDarkMode,
    bool? isAnalyticsEnabled,
    String? activeLanguage,
    String? themeMode,
    String? primaryColor,
    String? storagePath,
    int? autoSaveInterval,
    String? llmProvider,
    String? apiKey,
    String? llmModel,
    bool? isLoading,
    String? error,
    SettingsConfigurationModel? configuration,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isAnalyticsEnabled: isAnalyticsEnabled ?? this.isAnalyticsEnabled,
      activeLanguage: activeLanguage ?? this.activeLanguage,
      themeMode: themeMode ?? this.themeMode,
      primaryColor: primaryColor ?? this.primaryColor,
      storagePath: storagePath ?? this.storagePath,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
      llmProvider: llmProvider ?? this.llmProvider,
      apiKey: apiKey ?? this.apiKey,
      llmModel: llmModel ?? this.llmModel,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      configuration: configuration ?? this.configuration,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState());

  Future<void> loadSettings() async {}
  void toggleDarkMode(bool value) => state = state.copyWith(isDarkMode: value);
  void setThemeMode(String mode) => state = state.copyWith(themeMode: mode);
  void setPrimaryColor(String color) => state = state.copyWith(primaryColor: color);
  void setStoragePath(String path) => state = state.copyWith(storagePath: path);
  void setAutoSaveInterval(int seconds) => state = state.copyWith(autoSaveInterval: seconds);
  void updateAutoSaveInterval(int seconds) => setAutoSaveInterval(seconds);
  Future<bool> resetToFactoryDefaults() async => true;
  void setLlmProvider(String provider) => state = state.copyWith(llmProvider: provider);
  void updateAiProvider(dynamic provider) {
    if (provider is AiProviderSettingsModel) {
      state = state.copyWith(
        llmProvider: provider.provider.label,
        configuration: state.configuration.copyWith(aiProvider: provider),
      );
    } else if (provider is String) {
      setLlmProvider(provider);
    }
  }

  void setApiKey(String key) => state = state.copyWith(apiKey: key);
  void setLlmModel(String model) => state = state.copyWith(llmModel: model);
  void toggleAnalytics(bool value) => state = state.copyWith(isAnalyticsEnabled: value);

  void updateLanguageConfiguration(dynamic value) {}
  void updateDateFormat(dynamic value) {}
  void toggleNotifications(bool value) {}
  void toggleSound(bool value) {}
  void toggleAiAutoSuggestions(bool value) {}
  void updateThemeMode(dynamic value) {}
  void toggleAnimations(bool value) {}
  void toggleHighContrast(bool value) {}
  void updateAccentColor(dynamic value) {}
  void toggleCompactDensity(bool value) {}
  void togglePluginAutoUpdates(bool value) {}
  void toggleLocalHistory(bool value) {}
  void toggleCrashReports(bool value) {}
}

final settingsNotifierProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
