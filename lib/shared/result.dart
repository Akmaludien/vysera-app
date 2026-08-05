/// Type-safe Result wrapper representing either Success(value) or Failure(error).
/// Framework Agnostic - Direct Dart port of JS Result.js.
sealed class Result<T, E extends Exception> {
  const Result();

  factory Result.success(T value) = Success<T, E>;
  factory Result.failure(E error) = Failure<T, E>;

  bool get isSuccess => this is Success<T, E>;
  bool get isFailure => this is Failure<T, E>;

  T? get valueOrNull => isSuccess ? (this as Success<T, E>).value : null;
  E? get errorOrNull => isFailure ? (this as Failure<T, E>).error : null;

  R fold<R>(R Function(E error) onFailure, R Function(T value) onSuccess) {
    if (this is Success<T, E>) {
      return onSuccess((this as Success<T, E>).value);
    } else {
      return onFailure((this as Failure<T, E>).error);
    }
  }
}

final class Success<T, E extends Exception> extends Result<T, E> {
  final T value;
  const Success(this.value);
}

final class Failure<T, E extends Exception> extends Result<T, E> {
  final E error;
  const Failure(this.error);
}
