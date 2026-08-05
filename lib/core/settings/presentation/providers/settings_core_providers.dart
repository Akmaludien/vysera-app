import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../storage/storage_service.dart';
import '../../data/defaults/settings_defaults.dart';
import '../../data/mappers/app_settings_mapper.dart';
import '../../data/repositories/settings_storage_repository.dart';
import '../../data/services/settings_service_impl.dart';
import '../../data/storage/in_memory_settings_storage.dart';
import '../../data/storage/settings_storage.dart';
import '../../data/storage/storage_service_settings_storage.dart';
import '../../domain/entities/ai_provider_config.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/services/settings_service.dart';
import '../../domain/validation/settings_validator.dart';

// ---------------------------------------------------------------------------
// Settings Core providers (WP22-B)
//
// These wire the Settings Core domain/data layers into Riverpod so the UI
// (WP22-A) can consume them. They are additive: they do not replace or
// override any existing provider in the app.
// ---------------------------------------------------------------------------

/// Global storage service provider. The app currently defines only the
/// abstract [StorageService]; concrete wiring can be supplied by overriding
/// this provider (e.g. in main() or tests). Defaults to null, in which case
/// the Settings Core falls back to an in-memory store.
final globalStorageServiceProvider = Provider<StorageService?>((ref) => null);

/// Adapts the existing global [StorageService] into the Settings Core port.
/// Falls back to an in-memory store so the module works even before a real
/// storage backend is wired. Tests may override this provider.
final settingsStorageProvider = Provider<SettingsStorage>((ref) {
  final global = ref.watch(globalStorageServiceProvider);
  if (global != null) {
    return StorageServiceSettingsStorage(global);
  }
  return InMemorySettingsStorage();
});

final settingsMapperProvider =
    Provider<AppSettingsMapper>((ref) => const AppSettingsMapper());

final settingsValidatorProvider =
    Provider<SettingsValidator>((ref) => const SettingsValidator());

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsStorageRepository(
    storage: ref.watch(settingsStorageProvider),
    mapper: ref.watch(settingsMapperProvider),
  );
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsServiceImpl(
    repository: ref.watch(settingsRepositoryProvider),
    validator: ref.watch(settingsValidatorProvider),
    mapper: ref.watch(settingsMapperProvider),
  );
});

/// Async snapshot of the current settings, loaded on first read.
final settingsCoreProvider =
    AsyncNotifierProvider<SettingsCoreNotifier, AppSettings>(
        SettingsCoreNotifier.new);

class SettingsCoreNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() {
    return ref.watch(settingsServiceProvider).getSettings();
  }

  /// Re-reads settings from the repository.
  Future<AppSettings> refresh() async {
    state = const AsyncLoading();
    final service = ref.read(settingsServiceProvider);
    state = await AsyncValue.guard(service.getSettings);
    return state.valueOrNull ?? SettingsDefaults.create();
  }

  /// Validates and persists a full settings snapshot.
  Future<AppSettings> save(AppSettings settings) async {
    state = const AsyncLoading();
    final service = ref.read(settingsServiceProvider);
    state = await AsyncValue.guard(() => service.updateSettings(settings));
    return state.valueOrNull ?? settings;
  }

  /// Restores factory defaults.
  Future<AppSettings> reset() async {
    state = const AsyncLoading();
    final service = ref.read(settingsServiceProvider);
    state = await AsyncValue.guard(service.resetSettings);
    return state.valueOrNull ?? SettingsDefaults.create();
  }
}

// ---------------------------------------------------------------------------
// AI provider configuration state (BYO API Key / Base URL)
// ---------------------------------------------------------------------------

/// Read-only list of configured AI providers.
final aiProvidersProvider = Provider<List<AIProviderConfig>>((ref) {
  final settings = ref.watch(settingsCoreProvider).valueOrNull;
  return settings?.aiProviders ?? const [];
});

/// Read-only provider config by identifier.
final aiProviderConfigProvider =
    Provider.family<AIProviderConfig?, String>((ref, provider) {
  final settings = ref.watch(settingsCoreProvider).valueOrNull;
  return settings?.providerConfig(provider);
});

/// Convenience controller for AI provider configuration updates.
final aiProviderControllerProvider =
    Provider<AIProviderController>((ref) => AIProviderController(ref));

class AIProviderController {
  final Ref ref;

  AIProviderController(this.ref);

  Future<AppSettings> save(AIProviderConfig config) {
    return ref.read(settingsServiceProvider).saveAIProvider(config);
  }

  Future<AppSettings> remove(String provider) {
    return ref.read(settingsServiceProvider).removeAIProvider(provider);
  }

  Future<AppSettings> setDefault(String provider) {
    return ref.read(settingsServiceProvider).setDefaultProvider(provider);
  }
}
