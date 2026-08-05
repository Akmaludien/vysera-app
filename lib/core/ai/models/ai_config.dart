import 'ai_provider.dart';

class AIConfig {
  final AIProvider defaultProvider;
  final String defaultModel;
  final double temperature;
  final Duration timeout;
  final int retryCount;
  final bool streamingEnabled;

  const AIConfig({
    this.defaultProvider = AIProvider.openai,
    this.defaultModel = 'gpt-4o',
    this.temperature = 0.7,
    this.timeout = const Duration(seconds: 30),
    this.retryCount = 2,
    this.streamingEnabled = true,
  });

  AIConfig copyWith({
    AIProvider? defaultProvider,
    String? defaultModel,
    double? temperature,
    Duration? timeout,
    int? retryCount,
    bool? streamingEnabled,
  }) {
    return AIConfig(
      defaultProvider: defaultProvider ?? this.defaultProvider,
      defaultModel: defaultModel ?? this.defaultModel,
      temperature: temperature ?? this.temperature,
      timeout: timeout ?? this.timeout,
      retryCount: retryCount ?? this.retryCount,
      streamingEnabled: streamingEnabled ?? this.streamingEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultProvider': defaultProvider.name,
        'defaultModel': defaultModel,
        'temperature': temperature,
        'timeoutSeconds': timeout.inSeconds,
        'retryCount': retryCount,
        'streamingEnabled': streamingEnabled,
      };

  factory AIConfig.fromJson(Map<String, dynamic> json) => AIConfig(
        defaultProvider: AIProvider.values.firstWhere(
          (e) => e.name == json['defaultProvider'],
          orElse: () => AIProvider.openai,
        ),
        defaultModel: json['defaultModel'] as String? ?? 'gpt-4o',
        temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
        timeout: Duration(seconds: json['timeoutSeconds'] as int? ?? 30),
        retryCount: json['retryCount'] as int? ?? 2,
        streamingEnabled: json['streamingEnabled'] as bool? ?? true,
      );
}
