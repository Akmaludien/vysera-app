import '../../models/ai_provider.dart';

class ProviderHealth {
  final AIProvider provider;
  final bool isAvailable;
  final Duration latency;
  final String? lastError;
  final int totalRequests;
  final int successfulRequests;

  const ProviderHealth({
    required this.provider,
    this.isAvailable = true,
    this.latency = Duration.zero,
    this.lastError,
    this.totalRequests = 0,
    this.successfulRequests = 0,
  });

  double get successRate => totalRequests == 0 ? 100.0 : (successfulRequests / totalRequests) * 100.0;

  ProviderHealth copyWith({
    bool? isAvailable,
    Duration? latency,
    String? lastError,
    int? totalRequests,
    int? successfulRequests,
  }) {
    return ProviderHealth(
      provider: provider,
      isAvailable: isAvailable ?? this.isAvailable,
      latency: latency ?? this.latency,
      lastError: lastError ?? this.lastError,
      totalRequests: totalRequests ?? this.totalRequests,
      successfulRequests: successfulRequests ?? this.successfulRequests,
    );
  }

  Map<String, dynamic> toJson() => {
        'provider': provider.name,
        'isAvailable': isAvailable,
        'latencyMs': latency.inMilliseconds,
        'lastError': lastError,
        'successRate': successRate,
        'totalRequests': totalRequests,
        'successfulRequests': successfulRequests,
      };
}
