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

class GeminiClient implements AIClient {
  final Dio dio;
  final APIKeyManager keyManager;

  GeminiClient({
    required this.dio,
    required this.keyManager,
  });

  @override
  AIProvider get provider => AIProvider.gemini;

  Map<String, dynamic> _buildBody(AIRequest request) {
    return {
      'contents': [
        {
          'parts': [
            {'text': request.prompt}
          ]
        }
      ],
      if (request.systemPrompt != null && request.systemPrompt!.isNotEmpty)
        'systemInstruction': {
          'parts': [
            {'text': request.systemPrompt}
          ]
        },
      'generationConfig': {
        'temperature': request.temperature ?? 0.7,
        if (request.maxTokens != null) 'maxOutputTokens': request.maxTokens,
      }
    };
  }

  @override
  Future<AIResponse> generate(AIRequest request) async {
    final apiKey = keyManager.getAPIKey(AIProvider.gemini);
    if (apiKey == null || apiKey.isEmpty) {
      throw const AIProviderException(
        'Gemini API key is missing. Configure key in APIKeyManager.',
        provider: AIProvider.gemini,
      );
    }

    final startTime = DateTime.now();
    final modelName = request.metadata['model'] as String? ?? 'gemini-1.5-pro';
    final url = 'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$apiKey';
    final body = _buildBody(request);

    try {
      final response = await dio.post(
        url,
        data: body,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final latency = DateTime.now().difference(startTime);
      final json = response.data as Map<String, dynamic>;

      final candidates = json['candidates'] as List<dynamic>? ?? [];
      final firstCandidate = candidates.isNotEmpty ? candidates.first as Map<String, dynamic> : {};
      final content = firstCandidate['content'] as Map<String, dynamic>? ?? {};
      final parts = content['parts'] as List<dynamic>? ?? [];
      final textContent = parts.isNotEmpty ? (parts.first as Map<String, dynamic>)['text'] as String? ?? '' : '';

      final usageObj = json['usageMetadata'] as Map<String, dynamic>? ?? {};
      final promptTokens = usageObj['promptTokenCount'] as int? ?? (request.prompt.length / 4).ceil();
      final completionTokens = usageObj['candidatesTokenCount'] as int? ?? (textContent.length / 4).ceil();

      return AIResponse(
        text: textContent,
        finishReason: firstCandidate['finishReason'] as String? ?? 'STOP',
        usage: TokenUsage.calculate(
          promptTokens: promptTokens,
          completionTokens: completionTokens,
        ),
        latency: latency,
        provider: provider,
        model: modelName,
        rawResponse: json,
      );
    } on DioException catch (e) {
      throw AIProviderException(
        e.message ?? 'Gemini API request failed',
        provider: provider,
        code: e.response?.statusCode?.toString(),
        details: e.response?.data,
      );
    }
  }

  @override
  Stream<AIResponse> stream(AIRequest request) async* {
    final apiKey = keyManager.getAPIKey(AIProvider.gemini);
    if (apiKey == null || apiKey.isEmpty) {
      throw const AIProviderException(
        'Gemini API key is missing for streaming.',
        provider: AIProvider.gemini,
      );
    }

    final modelName = request.metadata['model'] as String? ?? 'gemini-1.5-pro';
    final url = 'https://generativelanguage.googleapis.com/v1beta/models/$modelName:streamGenerateContent?alt=sse&key=$apiKey';
    final body = _buildBody(request);
    final startTime = DateTime.now();

    try {
      final response = await dio.post<ResponseBody>(
        url,
        data: body,
        options: Options(
          headers: {'Content-Type': 'application/json'},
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
            final candidates = json['candidates'] as List<dynamic>? ?? [];
            if (candidates.isNotEmpty) {
              final content = (candidates.first as Map<String, dynamic>)['content'] as Map<String, dynamic>? ?? {};
              final parts = content['parts'] as List<dynamic>? ?? [];
              if (parts.isNotEmpty) {
                final chunk = (parts.first as Map<String, dynamic>)['text'] as String? ?? '';
                accumulatedText += chunk;

                yield AIResponse(
                  text: accumulatedText,
                  finishReason: (candidates.first as Map<String, dynamic>)['finishReason'] as String? ?? 'STOP',
                  usage: TokenUsage.calculate(
                    promptTokens: (request.prompt.length / 4).ceil(),
                    completionTokens: (accumulatedText.length / 4).ceil(),
                  ),
                  latency: DateTime.now().difference(startTime),
                  provider: provider,
                  model: modelName,
                );
              }
            }
          } catch (_) {}
        }
      }
    } on DioException catch (e) {
      throw AIProviderException(
        e.message ?? 'Gemini SSE stream failed',
        provider: provider,
        details: e.response?.data,
      );
    }
  }

  @override
  Future<bool> checkHealth() async {
    final apiKey = keyManager.getAPIKey(AIProvider.gemini);
    return apiKey != null && apiKey.isNotEmpty;
  }
}
