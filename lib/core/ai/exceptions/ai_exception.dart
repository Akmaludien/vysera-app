import '../models/ai_provider.dart';

class AIException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const AIException(this.message, {this.code, this.details});

  @override
  String toString() => 'AIException: $message${code != null ? ' (Code: $code)' : ''}';
}

class AIProviderException extends AIException {
  final AIProvider provider;

  const AIProviderException(
    super.message, {
    required this.provider,
    super.code,
    super.details,
  });

  @override
  String toString() => 'AIProviderException [${provider.name}]: $message${code != null ? ' (Code: $code)' : ''}';
}

class AITimeoutException extends AIException {
  final Duration timeoutDuration;

  const AITimeoutException(
    super.message, {
    required this.timeoutDuration,
    super.code,
    super.details,
  });

  @override
  String toString() => 'AITimeoutException: $message (Duration: ${timeoutDuration.inSeconds}s)';
}

class AICancelledException extends AIException {
  const AICancelledException([super.message = 'AI generation request was cancelled by user or system.']);
}
