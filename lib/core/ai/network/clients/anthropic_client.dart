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

class AnthropicClient implements AIClient {
  final Dio dio;
  final APIKeyManager keyManager;

  AnthropicClient({
    required this.dio,
    required this.keyManager,
  });

  @override
  AIProvider get provider => AIProvider.anthropic;

  Map<String, dynamic> _buildBody(AIRequest request, {bool stream = false}) {
    return {
      'model': request.metadata['model'] as String? ?? 'claude-3-5-sonnet-20241022',
      'max_tokens': request.maxTokens ?? 1024,
      if (request.systemPrompt != null && request.systemPrompt!.isNotEmpty)
        'system': request.systemPrompt,
      'messages': [
        {'role': 'user', 'content': request.prompt},
      ],
      'temperature': request.temperature ?? 0.7,
      'stream': stream,
    };
  }

  @override
  Future<AIResponse> generate(AIRequest request) async {
    final apiKey = keyManager.getAPIKey(AIProvider.anthropic);
    if (apiKey == null || apiKey.isEmpty) {
      throw const AIProviderException(
        'Anthropic API key is missing. Configure key in APIKeyManager.',
        provider: AIProvider.anthropic,
      );
    }

    final startTime = DateTime.now();
    final body = _buildBody(request, stream: false);

    try {
      final response = await dio.post(
        'https://api.anthropic.com/v1/messages',
        data: body,
        options: Options(
          headers: {
            'x-api-key': apiKey,
            'anthropic-version': '2023-06-01',
            'Content-Type': 'application/json',
          },
        ),
      );

      final latency = DateTime.now().difference(startTime);
      final json = response.data as Map<String, dynamic>;

      final contentList = json['content'] as List<dynamic>? ?? [];
      final firstBlock = contentList.isNotEmpty ? contentList.first as Map<String, dynamic> : {};
      final textContent = firstBlock['text'] as String? ?? '';
      final stopReason = json['stop_reason'] as String? ?? 'end_turn';

      final usageObj = json['usage'] as Map<String, dynamic>? ?? {};
      final promptTokens = usageObj['input_tokens'] as int? ?? 0;
      final completionTokens = usageObj['output_tokens'] as int? ?? 0;

      return AIResponse(
        text: textContent,
        finishReason: stopReason,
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
        e.message ?? 'Anthropic API request failed',
        provider: provider,
        code: e.response?.statusCode?.toString(),
        details: e.response?.data,
      );
    }
  }

  @override
  Stream<AIResponse> stream(AIRequest request) async* {
    final apiKey = keyManager.getAPIKey(AIProvider.anthropic);
    if (apiKey == null || apiKey.isEmpty) {
      throw const AIProviderException(
        'Anthropic API key is missing for streaming.',
        provider: AIProvider.anthropic,
      );
    }

    final body = _buildBody(request, stream: true);
    final startTime = DateTime.now();

    try {
      final response = await dio.post<ResponseBody>(
        'https://api.anthropic.com/v1/messages',
        data: body,
        options: Options(
          headers: {
            'x-api-key': apiKey,
            'anthropic-version': '2023-06-01',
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
          try {
            final json = jsonDecode(payload) as Map<String, dynamic>;
            final type = json['type'] as String?;

            if (type == 'content_block_delta') {
              final delta = json['delta'] as Map<String, dynamic>? ?? {};
              final textChunk = delta['text'] as String? ?? '';
              accumulatedText += textChunk;

              yield AIResponse(
                text: accumulatedText,
                finishReason: 'max_tokens',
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
        e.message ?? 'Anthropic SSE stream failed',
        provider: provider,
        details: e.response?.data,
      );
    }
  }

  @override
  Future<bool> checkHealth() async {
    final apiKey = keyManager.getAPIKey(AIProvider.anthropic);
    return apiKey != null && apiKey.isNotEmpty;
  }
}
