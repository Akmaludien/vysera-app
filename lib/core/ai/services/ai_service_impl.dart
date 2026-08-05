import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/ai_provider.dart';
import '../models/ai_request.dart';
import '../models/ai_response.dart';
import '../models/ai_config.dart';
import '../models/token_usage.dart';
import '../exceptions/ai_exception.dart';
import '../adapters/ai_adapter_interface.dart';
import '../adapters/openai_adapter.dart';
import '../adapters/anthropic_adapter.dart';
import '../adapters/gemini_adapter.dart';
import '../adapters/openrouter_adapter.dart';
import '../adapters/ollama_adapter.dart';
import 'ai_service.dart';

class AIServiceImpl implements AIService {
  final AIConfig config;
  final Map<AIProvider, AIAdapter> _adapters;
  TokenUsage _totalUsage = const TokenUsage();
  bool _isCancelled = false;

  AIServiceImpl({
    required this.config,
    Map<AIProvider, AIAdapter>? adapters,
  }) : _adapters = adapters ??
            {
              AIProvider.openai: OpenAIAdapter(),
              AIProvider.anthropic: AnthropicAdapter(),
              AIProvider.gemini: GeminiAdapter(),
              AIProvider.openrouter: OpenRouterAdapter(),
              AIProvider.ollama: OllamaAdapter(),
            };

  @override
  TokenUsage get totalUsage => _totalUsage;

  @override
  void cancel() {
    _isCancelled = true;
    if (kDebugMode) {
      print('ℹ️ [AIServiceImpl]: Generation cancelled by request.');
    }
  }

  AIAdapter _selectAdapter(AIRequest request) {
    AIProvider providerType = config.defaultProvider;
    if (request.metadata.containsKey('provider')) {
      final reqProv = request.metadata['provider'];
      if (reqProv is AIProvider) {
        providerType = reqProv;
      } else if (reqProv is String) {
        providerType = AIProvider.values.firstWhere(
          (e) => e.name == reqProv,
          orElse: () => config.defaultProvider,
        );
      }
    }

    final adapter = _adapters[providerType] ?? _adapters[AIProvider.openai];
    if (adapter == null) {
      throw AIProviderException(
        'No suitable adapter registered for provider: ${providerType.name}',
        provider: providerType,
      );
    }
    return adapter;
  }

  @override
  Future<AIResponse> generate(AIRequest request) async {
    _isCancelled = false;
    final adapter = _selectAdapter(request);

    if (kDebugMode) {
      print('🚀 [AIServiceImpl]: Generating request via ${adapter.provider.name} adapter...');
    }

    int attempt = 0;
    while (attempt <= config.retryCount) {
      if (_isCancelled) {
        throw const AICancelledException();
      }

      try {
        final response = await adapter
            .generate(request, config)
            .timeout(config.timeout, onTimeout: () {
          throw AITimeoutException(
            'AI response timed out after ${config.timeout.inSeconds} seconds',
            timeoutDuration: config.timeout,
          );
        });

        if (_isCancelled) {
          throw const AICancelledException();
        }

        // Account token usage
        _totalUsage = _totalUsage + response.usage;

        if (kDebugMode) {
          print(
              '✅ [AIServiceImpl]: Received response from ${response.provider.name} in ${response.latency.inMilliseconds}ms. Tokens used: ${response.usage.totalTokens}');
        }

        return response;
      } catch (e) {
        attempt++;
        if (_isCancelled) {
          throw const AICancelledException();
        }
        if (e is AITimeoutException || e is AIProviderException || attempt > config.retryCount) {
          if (kDebugMode) {
            print('❌ [AIServiceImpl]: Request failed on attempt $attempt: $e');
          }
          rethrow;
        }
        if (kDebugMode) {
          print('⚠️ [AIServiceImpl]: Attempt $attempt failed, retrying...');
        }
        await Future.delayed(Duration(milliseconds: 200 * attempt));
      }
    }

    throw AIProviderException(
      'Failed to generate response after ${config.retryCount} retries',
      provider: adapter.provider,
    );
  }

  @override
  Stream<AIResponse> stream(AIRequest request) async* {
    _isCancelled = false;
    final adapter = _selectAdapter(request);

    if (kDebugMode) {
      print('🌊 [AIServiceImpl]: Streaming request via ${adapter.provider.name} adapter...');
    }

    final streamSubscription = adapter.stream(request, config);

    await for (final response in streamSubscription) {
      if (_isCancelled) {
        throw const AICancelledException();
      }
      _totalUsage = _totalUsage + response.usage;
      yield response;
    }
  }
}
