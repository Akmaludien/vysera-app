import 'ai_provider.dart';
import 'token_usage.dart';

class AIResponse {
  final String text;
  final String finishReason;
  final TokenUsage usage;
  final Duration latency;
  final AIProvider provider;
  final String model;
  final List<Map<String, dynamic>> toolCalls;
  final Map<String, dynamic> rawResponse;

  const AIResponse({
    required this.text,
    this.finishReason = 'stop',
    this.usage = const TokenUsage(),
    this.latency = Duration.zero,
    required this.provider,
    required this.model,
    this.toolCalls = const [],
    this.rawResponse = const {},
  });

  AIResponse copyWith({
    String? text,
    String? finishReason,
    TokenUsage? usage,
    Duration? latency,
    AIProvider? provider,
    String? model,
    List<Map<String, dynamic>>? toolCalls,
    Map<String, dynamic>? rawResponse,
  }) {
    return AIResponse(
      text: text ?? this.text,
      finishReason: finishReason ?? this.finishReason,
      usage: usage ?? this.usage,
      latency: latency ?? this.latency,
      provider: provider ?? this.provider,
      model: model ?? this.model,
      toolCalls: toolCalls ?? this.toolCalls,
      rawResponse: rawResponse ?? this.rawResponse,
    );
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'finishReason': finishReason,
        'usage': usage.toJson(),
        'latencyMs': latency.inMilliseconds,
        'provider': provider.name,
        'model': model,
        'toolCalls': toolCalls,
        'rawResponse': rawResponse,
      };

  factory AIResponse.fromJson(Map<String, dynamic> json) => AIResponse(
        text: json['text'] as String? ?? '',
        finishReason: json['finishReason'] as String? ?? 'stop',
        usage: json['usage'] != null
            ? TokenUsage.fromJson(json['usage'] as Map<String, dynamic>)
            : const TokenUsage(),
        latency: Duration(milliseconds: json['latencyMs'] as int? ?? 0),
        provider: AIProvider.values.firstWhere(
          (e) => e.name == json['provider'],
          orElse: () => AIProvider.openai,
        ),
        model: json['model'] as String? ?? 'gpt-4o',
        toolCalls: (json['toolCalls'] as List<dynamic>?)
                ?.map((e) => e as Map<String, dynamic>)
                .toList() ??
            const [],
        rawResponse: (json['rawResponse'] as Map<String, dynamic>?) ?? const {},
      );
}
