import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../../models/ai_provider.dart';
import '../../models/ai_request.dart';
import '../../models/ai_response.dart';
import '../../models/token_usage.dart';
import '../../exceptions/ai_exception.dart';
import '../auth/api_key_manager.dart';
import 'ai_client_interface.dart';

class OpenRouterClient implements AIClient {
  final Dio dio;
  final APIKeyManager keyManager;

  OpenRouterClient({
    required this.dio,
    required this.keyManager,
  });

  @override
  AIProvider get provider => AIProvider.openrouter;

  Map<String, dynamic> _buildBody(AIRequest request, {bool stream = false}) {
    return {
      'model': request.metadata['model'] as String? ?? 'meta-llama/llama-3.1-70b-instruct',
      'messages': [
        if (request.systemPrompt != null && request.systemPrompt!.isNotEmpty)
          {'role': 'system', 'content': request.systemPrompt},
        {'role': 'user', 'content': request.prompt},
      ],
      'temperature': request.temperature ?? 0.7,
      if (request.maxTokens != null) 'max_tokens': request.maxTokens,
      'stream': stream,
    };
  }

  @override
  Future<AIResponse> generate(AIRequest request) async {
    final apiKey = keyManager.getAPIKey(AIProvider.openrouter);
    if (apiKey == null || apiKey.isEmpty) {
      throw const AIProviderException(
        'OpenRouter API key is missing. Configure key in APIKeyManager.',
        provider: AIProvider.openrouter,
      );
    }

    final startTime = DateTime.now();
    final body = _buildBody(request, stream: false);

    try {
      final response = await dio.post(
        'https://openrouter.ai/api/v1/chat/completions',
        data: body,
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'HTTP-Referer': 'https://vysera.app',
            'X-Title': 'Vysera Personal Life OS',
            'Content-Type': 'application/json',
          },
        ),
      );

      final latency = DateTime.now().difference(startTime);
      final json = response.data as Map<String, dynamic>;

      final choices = json['choices'] as List<dynamic>? ?? [];
      final firstChoice = choices.isNotEmpty ? choices.first as Map<String, dynamic> : {};
      final messageObj = firstChoice['message'] as Map<String, dynamic>? ?? {};
      final textContent = messageObj['content'] as String? ?? '';
      final finishReason = firstChoice['finish_reason'] as String? ?? 'stop';

      final usageObj = json['usage'] as Map<String, dynamic>? ?? {};
      final promptTokens = usageObj['prompt_tokens'] as int? ?? 0;
      final completionTokens = usageObj['completion_tokens'] as int? ?? 0;

      return AIResponse(
        text: textContent,
        finishReason: finishReason,
        usage: TokenUsage.calculate(
          promptTokens: promptTokens,
          completionTokens: completionTokens,
        ),
        latency: latency,
        provider: provider,
        model: body['model'] as String,
        rawResponse: json,
      );
    } on DioException catch (e) {
      throw AIProviderException(
        e.message ?? 'OpenRouter API request failed',
        provider: provider,
        code: e.response?.statusCode?.toString(),
        details: e.response?.data,
      );
    }
  }

  @override
  Stream<AIResponse> stream(AIRequest request) async* {
    final apiKey = keyManager.getAPIKey(AIProvider.openrouter);
    if (apiKey == null || apiKey.isEmpty) {
      throw const AIProviderException(
        'OpenRouter API key is missing for streaming.',
        provider: AIProvider.openrouter,
      );
    }

    final body = _buildBody(request, stream: true);
    final startTime = DateTime.now();

    try {
      final response = await dio.post<ResponseBody>(
        'https://openrouter.ai/api/v1/chat/completions',
        data: body,
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'HTTP-Referer': 'https://vysera.app',
            'X-Title': 'Vysera Personal Life OS',
            'Content-Type': 'application/json',
          },
          responseType: ResponseType.stream,
        ),
      );

      final stream = response.data?.stream;
      if (stream == null) return;

      var accumulatedText = '';

      await for (final line in stream.map((chunk) => utf8.decode(chunk)).transform(const LineSplitter())) {
        if (line.startsWith('data: ')) {
          final payload = line.substring(6).trim();
          if (payload == '[DONE]') break;

          try {
            final json = jsonDecode(payload) as Map<String, dynamic>;
            final choices = json['choices'] as List<dynamic>? ?? [];
            if (choices.isNotEmpty) {
              final delta = (choices.first as Map<String, dynamic>)['delta'] as Map<String, dynamic>? ?? {};
              final contentChunk = delta['content'] as String? ?? '';
              accumulatedText += contentChunk;

              yield AIResponse(
                text: accumulatedText,
                finishReason: (choices.first as Map<String, dynamic>)['finish_reason'] as String? ?? 'length',
                usage: TokenUsage.calculate(
                  promptTokens: (request.prompt.length / 4).ceil(),
                  completionTokens: (accumulatedText.length / 4).ceil(),
                ),
                latency: DateTime.now().difference(startTime),
                provider: provider,
                model: body['model'] as String,
              );
            }
          } catch (_) {}
        }
      }
    } on DioException catch (e) {
      throw AIProviderException(
        e.message ?? 'OpenRouter SSE stream failed',
        provider: provider,
        details: e.response?.data,
      );
    }
  }

  @override
  Future<bool> checkHealth() async {
    final apiKey = keyManager.getAPIKey(AIProvider.openrouter);
    return apiKey != null && apiKey.isNotEmpty;
  }
}
