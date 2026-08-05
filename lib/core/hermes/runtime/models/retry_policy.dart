/// Policy controlling automatic retries for a workflow step or task.
class RetryPolicy {
  /// Maximum number of retry attempts (0 = no retry).
  final int maxRetries;

  /// Base delay between retries (ms). Used directly for fixed backoff, or as
  /// the base for exponential backoff.
  final int retryDelayMs;

  /// Whether to use exponential backoff (delay grows by 2^attempt).
  final bool exponentialBackoff;

  /// Optional list of error substrings that should NOT be retried.
  final List<String> nonRetryableErrors;

  const RetryPolicy({
    this.maxRetries = 0,
    this.retryDelayMs = 0,
    this.exponentialBackoff = false,
    this.nonRetryableErrors = const [],
  });

  bool get shouldRetry => maxRetries > 0;

  /// Computes the delay before retry [attempt] (0-indexed).
  Duration delayForAttempt(int attempt) {
    if (!exponentialBackoff) {
      return Duration(milliseconds: retryDelayMs);
    }
    final factor = 1 << (attempt + 1); // 2, 4, 8, ...
    return Duration(milliseconds: retryDelayMs * factor);
  }

  /// Whether [error] should be retried given the non-retryable list.
  bool isRetryable(String error) {
    for (final pattern in nonRetryableErrors) {
      if (error.contains(pattern)) return false;
    }
    return true;
  }

  const RetryPolicy.none()
      : maxRetries = 0,
        retryDelayMs = 0,
        exponentialBackoff = false,
        nonRetryableErrors = const [];

  Map<String, dynamic> toJson() => {
        'maxRetries': maxRetries,
        'retryDelayMs': retryDelayMs,
        'exponentialBackoff': exponentialBackoff,
        'nonRetryableErrors': nonRetryableErrors,
      };

  factory RetryPolicy.fromJson(Map<String, dynamic> json) {
    return RetryPolicy(
      maxRetries: json['maxRetries'] as int? ?? 0,
      retryDelayMs: json['retryDelayMs'] as int? ?? 0,
      exponentialBackoff: json['exponentialBackoff'] as bool? ?? false,
      nonRetryableErrors:
          (json['nonRetryableErrors'] as List<dynamic>? ?? const [])
              .map((e) => e as String)
              .toList(),
    );
  }
}
