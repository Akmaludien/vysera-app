import '../entities/ai_provider_config.dart';
import '../entities/app_settings.dart';
import 'settings_validation_result.dart';

/// Pure, framework-agnostic validation for application settings and
/// BYO AI provider configuration.
///
/// All rules are deterministic and side-effect free so the validator can be
/// used from UI (WP22-A) and tests alike.
class SettingsValidator {
  static const List<String> supportedLanguages = ['id', 'en'];

  static const List<String> supportedThemes = ['light', 'dark', 'system'];

  static const int minAutoSaveInterval = 5;

  static const int maxAutoSaveInterval = 3600;

  static const Set<String> knownProviders = {
    'openai',
    'anthropic',
    'gemini',
    'openrouter',
    'ollama',
    'custom',
  };

  const SettingsValidator();

  SettingsValidationResult validate(AppSettings settings) {
    final errors = <String, String>{};

    final theme = settings.base.theme;
    if (!supportedThemes.contains(theme)) {
      errors['theme'] =
          "Unsupported theme '$theme'. Use one of $supportedThemes.";
    }

    final language = settings.base.language;
    if (!supportedLanguages.contains(language)) {
      errors['language'] =
          "Unsupported language '$language'. Use one of $supportedLanguages.";
    }

    final interval = settings.base.autoSaveInterval;
    if (interval < minAutoSaveInterval || interval > maxAutoSaveInterval) {
      errors['autoSaveInterval'] =
          'Auto-save interval must be between $minAutoSaveInterval and $maxAutoSaveInterval seconds.';
    }

    // AI provider validation.
    final providerIds = <String>{};
    var defaultCount = 0;
    for (final p in settings.aiProviders) {
      final pid = p.provider.trim().toLowerCase();
      if (pid.isEmpty) {
        errors['aiProviders'] = 'AI provider identifier must not be empty.';
        continue;
      }
      if (!providerIds.add(pid)) {
        errors['aiProviders'] = "Duplicate AI provider '$pid'.";
      }
      if (p.enabled && !p.hasApiKey && pid != 'ollama') {
        errors['aiProviders.$pid'] =
            'Provider "$pid" is enabled but has no API key (BYO).';
      }
      if (p.hasBaseUrl && !_isValidUrl(p.baseUrl!)) {
        errors['aiProviders.$pid.baseUrl'] =
            'Provider "$pid" has an invalid base URL.';
      }
      if (p.isDefault) {
        defaultCount++;
        if (!p.enabled) {
          errors['aiProviders.$pid'] =
              'Provider "$pid" is marked default but disabled.';
        }
      }
    }
    if (defaultCount > 1) {
      errors['aiProviders'] = 'Only one AI provider can be the default.';
    }

    if (settings.customBaseUrl != null &&
        settings.customBaseUrl!.trim().isNotEmpty &&
        !_isValidUrl(settings.customBaseUrl!)) {
      errors['customBaseUrl'] = 'Custom base URL is invalid.';
    }

    return errors.isEmpty
        ? SettingsValidationResult.valid()
        : SettingsValidationResult.invalid(errors);
  }

  bool isValid(AppSettings settings) => validate(settings).isValid;

  /// Validates a single provider config in isolation.
  SettingsValidationResult validateProvider(AIProviderConfig config) {
    final errors = <String, String>{};
    final pid = config.provider.trim().toLowerCase();
    if (pid.isEmpty) {
      errors['provider'] = 'Provider identifier must not be empty.';
    }
    if (config.enabled && !config.hasApiKey && pid != 'ollama') {
      errors['apiKey'] = 'Provider "$pid" is enabled but has no API key (BYO).';
    }
    if (config.hasBaseUrl && !_isValidUrl(config.baseUrl!)) {
      errors['baseUrl'] = 'Base URL is invalid.';
    }
    return errors.isEmpty
        ? SettingsValidationResult.valid()
        : SettingsValidationResult.invalid(errors);
  }

  bool _isValidUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    return (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
