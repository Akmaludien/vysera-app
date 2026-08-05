import 'dart:async';

import '../models/workflow_run.dart';

/// Result of a background execution (the tracked handle for a fire-and-forget
/// task/workflow).
class BackgroundExecution {
  /// Unique execution id.
  final String id;

  /// Label for the execution (e.g. workflow name).
  final String label;

  /// The future that completes when the background work finishes.
  final Future<WorkflowRun?> future;

  /// Whether the execution was cancelled.
  bool cancelled;

  /// When the execution started.
  final DateTime startedAt;

  BackgroundExecution({
    required this.id,
    required this.label,
    required this.future,
    this.cancelled = false,
    DateTime? startedAt,
  }) : startedAt = startedAt ?? DateTime.now();

  /// Cancels the background work (best-effort: requests cancellation on the
  /// underlying run if it is a workflow run).
  void cancel({WorkflowRun? run}) {
    cancelled = true;
    run?.requestCancellation();
  }
}

/// Runs workflows/tasks in the background without blocking the caller.
///
/// The background executor tracks active executions, exposes their futures,
/// and supports cancellation. It is the "background execution" primitive of
/// the runtime — used by use cases to fire a workflow and return immediately.
class BackgroundExecutor {
  final Map<String, BackgroundExecution> _executions = {};
  final Map<String, WorkflowRun> _runs = {};

  /// Active background executions keyed by id.
  Map<String, BackgroundExecution> get executions =>
      Map.unmodifiable(_executions);

  /// Runs [operation] in the background, tracking it under [id].
  BackgroundExecution execute({
    required String id,
    required String label,
    required Future<WorkflowRun?> Function() operation,
  }) {
    final future = operation();
    final execution = BackgroundExecution(
      id: id,
      label: label,
      future: future,
    );
    _executions[id] = execution;
    future.whenComplete(() {
      _executions.remove(id);
    });
    return execution;
  }

  /// Tracks a workflow run so it can be cancelled/resumed.
  void trackRun(WorkflowRun run) {
    _runs[run.id] = run;
  }

  /// Requests cancellation of the background execution [id] (and its run).
  void cancel(String id) {
    final execution = _executions[id];
    execution?.cancel(run: _runs[id]);
  }

  /// Whether [id] is still running in the background.
  bool isActive(String id) => _executions.containsKey(id);

  Future<void> dispose() async {
    for (final execution in _executions.values.toList()) {
      execution.cancelled = true;
    }
    _executions.clear();
    _runs.clear();
  }
}
