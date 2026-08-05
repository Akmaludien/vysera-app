import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/settings_entity.dart';
import '../../../core/domain/usecases/settings_usecases.dart';
import '../../today/providers/today_dashboard_providers.dart';
import '../models/accent_color_settings_model.dart';
import '../models/language_settings_model.dart';
import '../models/settings_configuration_model.dart';
import '../models/theme_settings_model.dart';

final getSettingsUseCaseProvider =
    Provider((ref) => GetSettingsUseCase(ref.watch(settingsRepoProvider)));
final updateSettingsUseCaseProvider =
    Provider((ref) => UpdateSettingsUseCase(ref.watch(settingsRepoProvider)));
final resetSettingsUseCaseProvider =
    Provider((ref) => ResetSettingsUseCase(ref.watch(settingsRepoProvider)));
final exportWorkspaceUseCaseProvider =
    Provider((ref) => ExportWorkspaceUseCase(ref.watch(settingsRepoProvider)));
final importWorkspaceUseCaseProvider =
    Provider((ref) => ImportWorkspaceUseCase(ref.watch(settingsRepoProvider)));

class SettingsState {
  final SettingsEntity settings;
  final SettingsConfigurationModel configuration;
  final bool isLoading;
  final String? error;

  const SettingsState({
    required this.settings,
    this.configuration = const SettingsConfigurationModel(),
    this.isLoading = false,
    this.error,
  });

  SettingsState copyWith({
    SettingsEntity? settings,
    SettingsConfigurationModel? configuration,
    bool? isLoading,
    String? error,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      configuration: configuration ?? this.configuration,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final Ref ref;

  SettingsNotifier(this.ref)
      : super(SettingsState(
          settings: SettingsEntity(
            id: 'global_user_settings',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        )) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = ref.read(getSettingsUseCaseProvider);
    final res = await useCase.execute();

    if (res.isSuccess && res.valueOrNull != null) {
      state = state.copyWith(
        settings: res.valueOrNull!,
        isLoading: false,
      );
    } else {
      state =
          state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  Future<bool> updateSetting({
    String? theme,
    String? language,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? aiAutoSuggestions,
    String? defaultSpaceId,
    int? autoSaveInterval,
  }) async {
    final updated = state.settings.copyWith(
      theme: theme ?? state.settings.theme,
      language: language ?? state.settings.language,
      notificationsEnabled:
          notificationsEnabled ?? state.settings.notificationsEnabled,
      soundEnabled: soundEnabled ?? state.settings.soundEnabled,
      aiAutoSuggestions: aiAutoSuggestions ?? state.settings.aiAutoSuggestions,
      defaultSpaceId: defaultSpaceId ?? state.settings.defaultSpaceId,
      autoSaveInterval: autoSaveInterval ?? state.settings.autoSaveInterval,
    );
    return await _saveSettings(updated);
  }

  Future<void> updateTheme(String theme) async {
    final updated = state.settings.copyWith(theme: theme);
    await _saveSettings(updated);
  }

  Future<void> updateThemeMode(VyseraThemeMode mode) async {
    state = state.copyWith(
      configuration: state.configuration.copyWith(
        theme: state.configuration.theme.copyWith(mode: mode),
      ),
    );
    await updateTheme(mode == VyseraThemeMode.pitchBlack ? 'dark' : mode.name);
  }

  void toggleAnimations(bool enabled) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(
        theme: state.configuration.theme.copyWith(enableAnimations: enabled),
      ),
    );
  }

  void toggleHighContrast(bool enabled) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(
        theme: state.configuration.theme.copyWith(highContrast: enabled),
      ),
    );
  }

  void updateAccentColor(VyseraAccentColorPreset preset) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(
        accentColor:
            state.configuration.accentColor.copyWith(selectedPreset: preset),
      ),
    );
  }

  Future<void> updateLanguage(String language) async {
    final updated = state.settings.copyWith(language: language);
    await _saveSettings(updated);
  }

  Future<void> updateLanguageConfiguration(VyseraLanguage language) async {
    state = state.copyWith(
      configuration: state.configuration.copyWith(
        language: state.configuration.language.copyWith(language: language),
      ),
    );
    if (language != VyseraLanguage.systemDefault) {
      await updateLanguage(language.code);
    }
  }

  void updateDateFormat(VyseraDateFormat format) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(
        language: state.configuration.language.copyWith(dateFormat: format),
      ),
    );
  }

  void updateAiProvider(AiProviderSettingsModel settings) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(aiProvider: settings),
    );
  }

  void togglePluginAutoUpdates(bool enabled) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(pluginAutoUpdates: enabled),
    );
  }

  void toggleAnalytics(bool enabled) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(analyticsEnabled: enabled),
    );
  }

  void toggleCrashReports(bool enabled) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(crashReportsEnabled: enabled),
    );
  }

  void toggleLocalHistory(bool enabled) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(localHistoryEnabled: enabled),
    );
  }

  void toggleCompactDensity(bool enabled) {
    state = state.copyWith(
      configuration: state.configuration.copyWith(compactDensity: enabled),
    );
  }

  Future<void> toggleNotifications(bool enabled) async {
    final updated = state.settings.copyWith(notificationsEnabled: enabled);
    await _saveSettings(updated);
  }

  Future<void> toggleSound(bool enabled) async {
    final updated = state.settings.copyWith(soundEnabled: enabled);
    await _saveSettings(updated);
  }

  Future<void> toggleAiAutoSuggestions(bool enabled) async {
    final updated = state.settings.copyWith(aiAutoSuggestions: enabled);
    await _saveSettings(updated);
  }

  Future<void> updateAutoSaveInterval(int seconds) async {
    final updated = state.settings.copyWith(autoSaveInterval: seconds);
    await _saveSettings(updated);
  }

  Future<bool> _saveSettings(SettingsEntity settings) async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = ref.read(updateSettingsUseCaseProvider);
    final res = await useCase.execute(settings);
    if (res.isSuccess && res.valueOrNull != null) {
      state = state.copyWith(settings: res.valueOrNull!, isLoading: false);
      return true;
    } else {
      state =
          state.copyWith(isLoading: false, error: res.errorOrNull.toString());
      return false;
    }
  }

  Future<String?> exportWorkspace() async {
    final useCase = ref.read(exportWorkspaceUseCaseProvider);
    final res = await useCase.execute();
    return res.valueOrNull;
  }

  Future<bool> importWorkspace(String jsonPayload) async {
    final useCase = ref.read(importWorkspaceUseCaseProvider);
    final res = await useCase.execute(jsonPayload);
    return res.valueOrNull ?? false;
  }

  Future<bool> resetDefault() async {
    return await resetToFactoryDefaults();
  }

  Future<bool> resetToFactoryDefaults() async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = ref.read(resetSettingsUseCaseProvider);
    final res = await useCase.execute();
    if (res.isSuccess && res.valueOrNull != null) {
      state = state.copyWith(settings: res.valueOrNull!, isLoading: false);
      return true;
    } else {
      state =
          state.copyWith(isLoading: false, error: res.errorOrNull.toString());
      return false;
    }
  }
}

final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref);
});
