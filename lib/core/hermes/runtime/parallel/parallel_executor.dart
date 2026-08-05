import 'dart:async';
import 'dart:collection';

/// Executes a set of async operations with bounded parallelism.
///
/// This is the "parallel execution where applicable" primitive of the agent
/// runtime: independent workflow steps fan out across a worker pool with a
/// configurable concurrency limit. Results are collected keyed by the original
/// item key, preserving association.
class ParallelExecutor {
  /// Maximum number of operations running concurrently.
  final int concurrency;

  ParallelExecutor({this.concurrency = 4});

  /// Runs [operations] (a map of key → async function) with bounded
  /// parallelism, returning a map of key → result in the same order as input.
  ///
  /// If [failFast] is true, the first error aborts and rethrows; otherwise all
  /// operations are attempted and errors are collected in [ParallelResult].
  Future<ParallelResult> runAll<T>(
    Map<String, Future<T> Function()> operations, {
    bool failFast = false,
  }) async {
    if (operations.isEmpty) {
      return const ParallelResult(results: {}, errors: {});
    }

    final results = <String, dynamic>{};
    final errors = <String, Object>{};
    final keys = operations.keys.toList();
    final queue = Queue<String>.from(keys);
    final active = <String, Future<void>>{};
    final completer = Completer<void>();
    var failedFast = false;

    void startNext() {
      while (active.length < concurrency && queue.isNotEmpty && !failedFast) {
        final key = queue.removeFirst();
        final future = _runOne(key, operations[key]!, results, errors);
        active[key] = future;
        future.whenComplete(() {
          active.remove(key);
          if (failedFast) return;
          if (errors.containsKey(key) && failFast) {
            failedFast = true;
            if (!completer.isCompleted) {
              completer.completeError(errors[key]!);
            }
            return;
          }
          if (queue.isEmpty && active.isEmpty && !completer.isCompleted) {
            completer.complete();
          } else {
            startNext();
          }
        });
      }
      if (queue.isEmpty && active.isEmpty && !completer.isCompleted) {
        completer.complete();
      }
    }

    startNext();
    try {
      await completer.future;
    } catch (e) {
      rethrow;
    }

    return ParallelResult(
      results: results,
      errors: errors,
    );
  }

  Future<void> _runOne<T>(
    String key,
    Future<T> Function() operation,
    Map<String, dynamic> results,
    Map<String, Object> errors,
  ) async {
    try {
      results[key] = await operation();
    } catch (e) {
      errors[key] = e;
    }
  }
}

/// Result of a parallel execution: successful results and per-key errors.
class ParallelResult {
  final Map<String, dynamic> results;
  final Map<String, Object> errors;

  const ParallelResult({this.results = const {}, this.errors = const {}});

  bool get hasErrors => errors.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'results': results,
        'errors': errors.map((k, v) => MapEntry(k, v.toString())),
      };
}
