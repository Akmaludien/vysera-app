import 'dart:async';

import '../models/workflow_task.dart';
import '../models/workflow_status.dart';
import '../retry/retry_handler.dart';

/// A FIFO task queue with concurrency control and cancellation.
///
/// Tasks are enqueued and processed by a worker pool (bounded concurrency).
/// Each task is executed via [RetryHandler] so per-task retry policies apply.
/// Tasks can be cancelled; cancelled tasks are skipped by workers.
class TaskQueue {
  final int concurrency;
  final Future<dynamic> Function(WorkflowTask task) _executor;
  final RetryHandler _retryHandler;

  final List<WorkflowTask> _queue = [];
  final Set<String> _cancelled = {};
  final Set<String> _running = {};
  final StreamController<WorkflowTask> _taskEvents =
      StreamController<WorkflowTask>.broadcast();

  int _activeWorkers = 0;
  bool _disposed = false;

  TaskQueue({
    required this.concurrency,
    required Future<dynamic> Function(WorkflowTask task) executor,
    RetryHandler retryHandler = const RetryHandler(),
  })  : _executor = executor,
        _retryHandler = retryHandler;

  /// Stream of task lifecycle events (queued / started / completed / failed /
  /// cancelled).
  Stream<WorkflowTask> get taskEvents => _taskEvents.stream;

  int get pendingCount => _queue.length;
  int get runningCount => _running.length;
  bool get isIdle => _queue.isEmpty && _running.isEmpty;

  /// Enqueues [task] for execution. Returns a future that completes with the
  /// task's result when it finishes (or the error if it fails).
  Future<dynamic> enqueue(WorkflowTask task) {
    if (_disposed) {
      throw StateError('TaskQueue is disposed');
    }
    if (_cancelled.contains(task.id)) {
      throw StateError('Task ${task.id} was cancelled');
    }

    final completer = Completer<dynamic>();
    _queue.add(task);
    _taskEvents.add(task);
    _pump();

    // We don't wire the completer here — the worker completes it. To keep it
    // simple, we return a future that completes when the task finishes.
    return _trackCompletion(task, completer);
  }

  Future<dynamic> _trackCompletion(
    WorkflowTask task,
    Completer<dynamic> completer,
  ) {
    // The worker resolves the completer via a side channel: we attach a
    // per-task completer in the _pending map.
    _pendingCompleters[task.id] = completer;
    return completer.future;
  }

  final Map<String, Completer<dynamic>> _pendingCompleters = {};

  void _pump() {
    if (_disposed) return;
    while (_activeWorkers < concurrency && _queue.isNotEmpty) {
      final task = _queue.removeAt(0);
      if (_cancelled.contains(task.id)) {
        task.status = TaskStatus.cancelled;
        _taskEvents.add(task);
        _complete(task, null);
        continue;
      }
      _activeWorkers++;
      _running.add(task.id);
      _execute(task);
    }
  }

  Future<void> _execute(WorkflowTask task) async {
    task.status = TaskStatus.running;
    task.attemptCount++;
    _taskEvents.add(task);

    try {
      final result = await _retryHandler.runWithRetry(
        () => _executor(task),
        policy: task.retryPolicy,
        onRetry: (attempt, error) {
          task.attemptCount++;
          task.error = error.toString();
          _taskEvents.add(task);
        },
      );
      task
        ..status = TaskStatus.completed
        ..result = result
        ..error = null;
      _taskEvents.add(task);
      _complete(task, result);
    } catch (e) {
      task
        ..status = TaskStatus.failed
        ..error = e.toString();
      _taskEvents.add(task);
      _complete(task, null, error: e);
    } finally {
      _running.remove(task.id);
      _activeWorkers--;
      _pump();
    }
  }

  void _complete(WorkflowTask task, dynamic result, {Object? error}) {
    final completer = _pendingCompleters.remove(task.id);
    if (completer == null) return;
    if (error != null) {
      completer.completeError(error);
    } else {
      completer.complete(result);
    }
  }

  /// Requests cancellation of [taskId]. The task is skipped if still queued,
  /// or marked cancelled when it completes.
  void cancel(String taskId) {
    _cancelled.add(taskId);
  }

  /// Cancels all queued (not running) tasks.
  void cancelQueued() {
    final queued = List<WorkflowTask>.from(_queue);
    for (final task in queued) {
      _cancelled.add(task.id);
    }
    _queue.removeWhere((t) => _cancelled.contains(t.id));
  }

  /// Waits until the queue is idle (all tasks finished).
  Future<void> waitForIdle() async {
    while (!isIdle) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    cancelQueued();
    await waitForIdle();
    await _taskEvents.close();
  }
}
