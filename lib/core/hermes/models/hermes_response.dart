import 'execution_plan.dart';

class HermesResponse {
  final String text;
  final ExecutionPlan? executionPlan;
  final List<Map<String, dynamic>> executedToolLogs;
  final Duration latency;
  final int tokensUsed;
  final String provider;
  final String model;

  const HermesResponse({
    required this.text,
    this.executionPlan,
    this.executedToolLogs = const [],
    this.latency = Duration.zero,
    this.tokensUsed = 0,
    required this.provider,
    required this.model,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'executionPlan': executionPlan?.toJson(),
        'executedToolLogs': executedToolLogs,
        'latencyMs': latency.inMilliseconds,
        'tokensUsed': tokensUsed,
        'provider': provider,
        'model': model,
      };
}
