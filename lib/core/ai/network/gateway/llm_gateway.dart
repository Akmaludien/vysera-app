import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../models/ai_provider.dart';
import '../../models/ai_request.dart';
import '../../models/ai_response.dart';
import '../../models/ai_config.dart';
import '../../exceptions/ai_exception.dart';
import '../clients/ai_client_interface.dart';
import 'provider_health.dart';

class LLMGateway {
  final Map<AIProvider, AIClient> clients;
  final AIConfig config;
  final Map<AIProvider, ProviderHealth> _healthMap = {};

  LLMGateway({
    required this.clients,
    required this.config,
  }) {
    for (var provider in AIProvider.values) {
      _healthMap[provider] = ProviderHealth(provider: provider);
    }
  }

  Map<AIProvider, ProviderHealth> get healthMap => Map.unmodifiable(_healthMap);

  AIClient _resolveClient(AIProvider provider, AIProvider? fallback) {
    if (clients.containsKey(provider)) {
      return clients[provider]!;
    }
    if (fallback != null && clients.containsKey(fallback)) {
      if (kDebugMode) {
        print('🔀 [LLMGateway]: Primary provider ${provider.name} unavailable, falling back to ${fallback.name}');
      }
      return clients[fallback]!;
    }
    // Default to first available client
    if (clients.isNotEmpty) {
      return clients.values.first;
    }
    throw const AIException('No AI clients registered in LLMGateway.');
  }

  void _recordSuccess(AIProvider provider, Duration latency) {
    final current = _healthMap[provider] ?? ProviderHealth(provider: provider);
    _healthMap[provider] = current.copyWith(
      isAvailable: true,
      latency: latency,
      totalRequests: current.totalRequests + 1,
      successfulRequests: current.successfulRequests + 1,
    );
  }

  void _recordFailure(AIProvider provider, String error) {
    final current = _healthMap[provider] ?? ProviderHealth(provider: provider);
    _healthMap[provider] = current.copyWith(
      isAvailable: false,
      lastError: error,
      totalRequests: current.totalRequests + 1,
    );
  }

  Future<AIResponse> generate(
    AIRequest request, {
    AIProvider? preferredProvider,
    AIProvider? fallbackProvider,
  }) async {
    final targetProvider = preferredProvider ?? config.defaultProvider;
    final client = _resolveClient(targetProvider, fallbackProvider ?? AIProvider.ollama);

    int attempt = 0;
    final maxRetries = config.retryCount;
    String lastErrorMsg = '';

    while (attempt <= maxRetries) {
      final startTime = DateTime.now();
      try {
        if (kDebugMode) {
          print('🌐 [LLMGateway]: Routing request to ${client.provider.name} (Attempt ${attempt + 1}/${maxRetries + 1})');
        }

        final response = await client.generate(request).timeout(
          config.timeout,
          onTimeout: () {
            throw AITimeoutException(
              'Request timed out after ${config.timeout.inSeconds}s',
              timeoutDuration: config.timeout,
            );
          },
        );

        final latency = DateTime.now().difference(startTime);
        _recordSuccess(client.provider, latency);
        return response;
      } catch (e) {
        attempt++;
        lastErrorMsg = e.toString();
        _recordFailure(client.provider, lastErrorMsg);

        if (attempt > maxRetries) {
          if (fallbackProvider != null && fallbackProvider != client.provider && clients.containsKey(fallbackProvider)) {
            if (kDebugMode) {
              print('🚨 [LLMGateway]: ${client.provider.name} failed after $maxRetries retries. Attempting fallback to ${fallbackProvider.name}...');
            }
            final fallbackClient = clients[fallbackProvider]!;
            final fallbackStart = DateTime.now();
            final fallbackResponse = await fallbackClient.generate(request);
            _recordSuccess(fallbackProvider, DateTime.now().difference(fallbackStart));
            return fallbackResponse;
          }
          rethrow;
        }

        // Exponential backoff with jitter
        final backoffMs = (pow(2, attempt) * 200 + Random().nextInt(100)).toInt();
        if (kDebugMode) {
          print('⏳ [LLMGateway]: Backoff waiting ${backoffMs}ms before attempt ${attempt + 1}...');
        }
        await Future.delayed(Duration(milliseconds: backoffMs));
      }
    }

    throw AIProviderException(
      'LLMGateway failed after $maxRetries attempts: $lastErrorMsg',
      provider: client.provider,
    );
  }

  Stream<AIResponse> stream(
    AIRequest request, {
    AIProvider? preferredProvider,
    AIProvider? fallbackProvider,
  }) async* {
    final targetProvider = preferredProvider ?? config.defaultProvider;
    final client = _resolveClient(targetProvider, fallbackProvider ?? AIProvider.ollama);

    if (kDebugMode) {
      print('🌊 [LLMGateway]: Streaming request via ${client.provider.name}');
    }

    final startTime = DateTime.now();
    try {
      yield* client.stream(request);
      _recordSuccess(client.provider, DateTime.now().difference(startTime));
    } catch (e) {
      _recordFailure(client.provider, e.toString());
      rethrow;
    }
  }
}
