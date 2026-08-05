import 'dart:async';

import '../models/retry_policy.dart';

/// Executes an async operation with retry semantics defined by [RetryPolicy].
///
/// Used by the task queue and the agent loop to apply automatic retries with
/// optional exponential backoff and non-retryable error filtering.
class RetryHandler {
  const RetryHandler();

  /// Runs [operation], retrying up to [policy.maxRetries] times.
  ///
  /// Returns the first successful result. Throws the last error when all
  /// attempts fail, or immediately when the error matches a non-retryable
  /// pattern. [onRetry] is invoked before each retry with the attempt index
  /// and the error.
  Future<T> runWithRetry<T>(
    Future<T> Function() operation, {
    required RetryPolicy policy,
    FutureOr<void> Function(int attempt, Object error)? onRetry,
  }) async {
    if (!policy.shouldRetry) {
      return operation();
    }

    var attempt = 0;
    Object lastError = StateError('Unknown retry error');
    while (attempt <= policy.maxRetries) {
      try {
        return await operation();
      } catch (e) {
        lastError = e;
        if (attempt >= policy.maxRetries) {
          break;
        }
        final errorText = e.toString();
        if (!policy.isRetryable(errorText)) {
          break;
        }
        await onRetry?.call(attempt, e);
        final delay = policy.delayForAttempt(attempt);
        if (delay > Duration.zero) {
          await Future<void>.delayed(delay);
        }
        attempt++;
      }
    }
    throw lastError;
  }
}
