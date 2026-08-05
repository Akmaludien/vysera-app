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

class OllamaClient implements AIClient {
  final Dio dio;
  final APIKeyManager keyManager;

  OllamaClient({
    required this.dio,
    required this.keyManager,
  });

  @override
  AIProvider get provider => AIProvider.ollama;

  Map<String, dynamic> _buildBody(AIRequest request, {bool stream = false}) {
    return {
      'model': request.metadata['model'] as String? ?? 'llama3:latest',
      'messages': [
        if (request.systemPrompt != null && request.systemPrompt!.isNotEmpty)
          {'role': 'system', 'content': request.systemPrompt},
        {'role': 'user', 'content': request.prompt},
      ],
      'stream': stream,
      'options': {
        'temperature': request.temperature ?? 0.7,
        if (request.maxTokens != null) 'num_predict': request.maxTokens,
      }
    };
  }

  @override
  Future<AIResponse> generate(AIRequest request) async {
    final baseUrl = keyManager.ollamaEndpoint;
    final startTime = DateTime.now();
    final body = _buildBody(request, stream: false);

    try {
      final response = await dio.post(
        '$baseUrl/api/chat',
        data: body,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final latency = DateTime.now().difference(startTime);
      final json = response.data as Map<String, dynamic>;

      final messageObj = json['message'] as Map<String, dynamic>? ?? {};
      final textContent = messageObj['content'] as String? ?? '';

      final promptEvalCount = json['prompt_eval_count'] as int? ?? (request.prompt.length / 4).ceil();
      final evalCount = json['eval_count'] as int? ?? (textContent.length / 4).ceil();

      return AIResponse(
        text: textContent,
        finishReason: 'stop',
        usage: TokenUsage.calculate(
          promptTokens: promptEvalCount,
          completionTokens: evalCount,
          promptPricePerK: 0.0, // Local Ollama = $0
          completionPricePerK: 0.0,
        ),
        latency: latency,
        provider: provider,
        model: body['model'] as String,
        rawResponse: json,
      );
    } on DioException catch (e) {
      throw AIProviderException(
        e.message ?? 'Ollama local server request failed',
        provider: provider,
        code: e.response?.statusCode?.toString(),
        details: e.response?.data,
      );
    }
  }

  @override
  Stream<AIResponse> stream(AIRequest request) async* {
    final baseUrl = keyManager.ollamaEndpoint;
    final body = _buildBody(request, stream: true);
    final startTime = DateTime.now();

    try {
      final response = await dio.post<ResponseBody>(
        '$baseUrl/api/chat',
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
        if (line.trim().isNotEmpty) {
          try {
            final json = jsonDecode(line) as Map<String, dynamic>;
            final messageObj = json['message'] as Map<String, dynamic>? ?? {};
            final contentChunk = messageObj['content'] as String? ?? '';
            accumulatedText += contentChunk;
            final isDone = json['done'] as bool? ?? false;

            yield AIResponse(
              text: accumulatedText,
              finishReason: isDone ? 'stop' : 'length',
              usage: TokenUsage.calculate(
                promptTokens: (request.prompt.length / 4).ceil(),
                completionTokens: (accumulatedText.length / 4).ceil(),
                promptPricePerK: 0.0,
                completionPricePerK: 0.0,
              ),
              latency: DateTime.now().difference(startTime),
              provider: provider,
              model: body['model'] as String,
            );
          } catch (_) {}
        }
      }
    } on DioException catch (e) {
      throw AIProviderException(
        e.message ?? 'Ollama stream failed',
        provider: provider,
        details: e.response?.data,
      );
    }
  }

  @override
  Future<bool> checkHealth() async {
    try {
      final response = await dio.get('${keyManager.ollamaEndpoint}/api/version').timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
