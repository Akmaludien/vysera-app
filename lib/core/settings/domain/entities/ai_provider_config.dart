/// Configuration for a single AI provider, supporting BYO (Bring-Your-Own)
/// API Key and Base URL. This is a pure configuration value object — it does
/// NOT integrate or invoke any AI model.
class AIProviderConfig {
  /// Provider identifier, e.g. 'openai', 'anthropic', 'gemini',
  /// 'openrouter', 'ollama', or 'custom'.
  final String provider;

  /// User-supplied API key (BYO). Stored in plain within the app's own
  /// storage; consumers are responsible for secure handling / masking.
  final String? apiKey;

  /// Optional custom endpoint (BYO Base URL). Defaults to the provider's
  /// official endpoint when null.
  final String? baseUrl;

  /// Default model name used by this provider, e.g. 'gpt-4o'.
  final String? model;

  /// Whether this provider is active/enabled.
  final bool enabled;

  /// Whether this provider is the default provider.
  final bool isDefault;

  const AIProviderConfig({
    required this.provider,
    this.apiKey,
    this.baseUrl,
    this.model,
    this.enabled = false,
    this.isDefault = false,
  });

  bool get hasApiKey => apiKey != null && apiKey!.trim().isNotEmpty;

  bool get hasBaseUrl => baseUrl != null && baseUrl!.trim().isNotEmpty;

  AIProviderConfig copyWith({
    String? provider,
    String? apiKey,
    String? baseUrl,
    String? model,
    bool? enabled,
    bool? isDefault,
  }) {
    return AIProviderConfig(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      enabled: enabled ?? this.enabled,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'provider': provider,
        'apiKey': apiKey,
        'baseUrl': baseUrl,
        'model': model,
        'enabled': enabled,
        'isDefault': isDefault,
      };

  factory AIProviderConfig.fromJson(Map<String, dynamic> json) {
    return AIProviderConfig(
      provider: json['provider'] as String? ?? 'custom',
      apiKey: json['apiKey'] as String?,
      baseUrl: json['baseUrl'] as String?,
      model: json['model'] as String?,
      enabled: json['enabled'] as bool? ?? false,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  /// Returns a copy whose API key is masked, safe for display/export.
  AIProviderConfig masked() {
    return AIProviderConfig(
      provider: provider,
      apiKey: apiKey == null ? null : _mask(apiKey!),
      baseUrl: baseUrl,
      model: model,
      enabled: enabled,
      isDefault: isDefault,
    );
  }

  static String _mask(String key) {
    if (key.length <= 8) return '****';
    return '${key.substring(0, 4)}****${key.substring(key.length - 4)}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AIProviderConfig &&
          other.provider == provider &&
          other.apiKey == apiKey &&
          other.baseUrl == baseUrl &&
          other.model == model &&
          other.enabled == enabled &&
          other.isDefault == isDefault;

  @override
  int get hashCode =>
      Object.hash(provider, apiKey, baseUrl, model, enabled, isDefault);

  @override
  String toString() =>
      'AIProviderConfig(provider: $provider, enabled: $enabled, '
      'isDefault: $isDefault, hasApiKey: $hasApiKey, hasBaseUrl: $hasBaseUrl)';
}
