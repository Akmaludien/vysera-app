import 'dart:async';

import 'agent/agent_loop.dart';
import 'background/background_executor.dart';
import 'models/workflow_checkpoint.dart';
import 'models/workflow_definition.dart';
import 'models/workflow_exception.dart';
import 'models/workflow_result.dart';
import 'models/workflow_run.dart';
import 'models/workflow_status.dart';
import 'parallel/parallel_executor.dart';
import 'persistence/workflow_persistence.dart';
import 'state/workflow_state_machine.dart';

/// The workflow runtime orchestrator — the public facade of the agent runtime.
///
/// Owns:
///   * **Workflow definitions** — register/lookup/remove.
///   * **Runs** — create, start (sync or background), cancel, resume, inspect.
///   * **Persistence** — definitions/runs/checkpoints via [WorkflowPersistence].
///   * **Agent loop** — the executor of multi-step plans.
///   * **Task queue / parallel / background** — execution primitives.
///
/// The runtime is the layer the rest of Hermes (and the UI) interacts with for
/// multi-step agent execution. It keeps business logic isolated under
/// `lib/core/hermes/runtime/` and preserves Clean Architecture (depends on
/// abstractions, not on UI or prior-phase internals).
class WorkflowRuntime {
  final AgentLoop agentLoop;
  final WorkflowPersistence persistence;
  final BackgroundExecutor backgroundExecutor;
  final ParallelExecutor parallelExecutor;

  final Map<String, WorkflowDefinition> _definitions = {};
  final Map<String, WorkflowRun> _runs = {};
  final StreamController<WorkflowRun> _runEvents =
      StreamController<WorkflowRun>.broadcast();

  WorkflowRuntime({
    required this.agentLoop,
    required this.persistence,
    BackgroundExecutor? backgroundExecutor,
    ParallelExecutor? parallelExecutor,
  })  : backgroundExecutor = backgroundExecutor ?? BackgroundExecutor(),
        parallelExecutor = parallelExecutor ?? ParallelExecutor();

  /// Stream of run lifecycle events (created / updated / finished).
  Stream<WorkflowRun> get runEvents => _runEvents.stream;

  /// All registered workflow definitions.
  List<WorkflowDefinition> get definitions => _definitions.values.toList(growable: false);

  /// All known runs (live + finished).
  List<WorkflowRun> get runs => _runs.values.toList(growable: false);

  /// A single definition by id, or null.
  WorkflowDefinition? definition(String id) => _definitions[id];

  /// A single run by id, or null.
  WorkflowRun? run(String id) => _runs[id];

  // ── Definition lifecycle ─────────────────────────────────────────────

  /// Registers a workflow definition. Optionally persists it.
  Future<void> registerWorkflow(
    WorkflowDefinition definition, {
    bool persist = true,
  }) async {
    _definitions[definition.id] = definition;
    if (persist) {
      await persistence.saveDefinition(definition);
    }
  }

  /// Removes a workflow definition.
  Future<void> unregisterWorkflow(String workflowId) async {
    _definitions.remove(workflowId);
    await persistence.deleteDefinition(workflowId);
  }

  /// Loads all persisted definitions into the registry.
  Future<void> loadDefinitions() async {
    final defs = await persistence.loadAllDefinitions();
    for (final d in defs) {
      _definitions[d.id] = d;
    }
  }

  // ── Run lifecycle ────────────────────────────────────────────────────

  /// Creates a new run for [workflowId] with [input].
  WorkflowRun createRun(
    String workflowId, {
    Map<String, dynamic> input = const {},
    String? runId,
  }) {
    final definition = _definitions[workflowId];
    if (definition == null) {
      throw WorkflowNotFoundException(workflowId);
    }
    final run = WorkflowRun(
      id: runId ?? 'run_${DateTime.now().millisecondsSinceEpoch}',
      workflowId: workflowId,
      name: definition.name,
      status: WorkflowRunStatus.pending,
      input: input,
    );
    _runs[run.id] = run;
    _runEvents.add(run);
    return run;
  }

  /// Starts [run] synchronously, awaiting completion. Returns the result.
  Future<WorkflowResult> startRun(WorkflowRun run) async {
    final definition = _definitions[run.workflowId];
    if (definition == null) {
      throw WorkflowNotFoundException(run.workflowId);
    }
    if (run.isActive && run.status != WorkflowRunStatus.pending) {
      throw WorkflowAlreadyRunningException(run.id);
    }

    _emit(run);
    try {
      final completed = await agentLoop.run(
        definition: definition,
        run: run,
        onCheckpoint: (r, stepId) async {
          await _saveCheckpoint(r, stepId);
          _emit(r);
        },
      );
      await _persistRun(completed);
      _emit(completed);
      return WorkflowResult(
        run: completed,
        success: completed.status == WorkflowRunStatus.completed,
        output: completed.output,
        error: completed.error,
        duration: completed.duration,
      );
    } catch (e) {
      await _persistRun(run);
      _emit(run);
      return WorkflowResult(
        run: run,
        success: false,
        error: e.toString(),
        duration: run.duration,
      );
    }
  }

  /// Starts [workflowId] with [input] in the background. Returns the handle.
  BackgroundExecution startRunInBackground(
    String workflowId, {
    Map<String, dynamic> input = const {},
    String? runId,
  }) {
    final run = createRun(workflowId, input: input, runId: runId);
    backgroundExecutor.trackRun(run);
    return backgroundExecutor.execute(
      id: run.id,
      label: run.name,
      operation: () async {
        await startRun(run);
        return run;
      },
    );
  }

  /// Cancels a running run (requests cancellation; the loop checks between
  /// steps).
  void cancelRun(String runId) {
    final run = _runs[runId];
    if (run == null) {
      throw WorkflowRunNotFoundException(runId);
    }
    run.requestCancellation();
    backgroundExecutor.cancel(runId);
    _emit(run);
  }

  /// Pauses a running run (best-effort: requests a pause between steps).
  void pauseRun(String runId) {
    final run = _runs[runId];
    if (run == null) throw WorkflowRunNotFoundException(runId);
    if (WorkflowStateMachine.canTransition(run, WorkflowRunStatus.paused)) {
      WorkflowStateMachine.transition(run, WorkflowRunStatus.paused);
      _persistRun(run);
      _emit(run);
    }
  }

  /// Resumes a run from its latest checkpoint (or from the beginning).
  Future<WorkflowResult> resumeRun(String runId) async {
    final run = _runs[runId];
    if (run == null) throw WorkflowRunNotFoundException(runId);

    final checkpoint = await persistence.loadCheckpoint(runId);
    if (checkpoint == null) {
      // No checkpoint: restart from scratch (reset completed steps).
      run
        ..status = WorkflowRunStatus.pending
        ..cancellationRequested = false;
      _runs[runId] = run;
      return startRun(run);
    }

    // Restore from checkpoint snapshot.
    final restored = checkpoint.snapshot;
    restored
      ..status = WorkflowRunStatus.resumed
      ..cancellationRequested = false;
    _runs[runId] = restored;
    return startRun(restored);
  }

  /// Latest checkpoint for [runId], or null.
  Future<WorkflowCheckpoint?> checkpointFor(String runId) =>
      persistence.loadCheckpoint(runId);

  // ── Internals ────────────────────────────────────────────────────────

  Future<void> _saveCheckpoint(WorkflowRun run, String stepId) async {
    final definition = _definitions[run.workflowId];
    if (definition == null) return;
    // Find the next step to resume from (after stepId).
    final index = definition.steps.indexWhere((s) => s.id == stepId);
    final resumeFrom = index >= 0 && index + 1 < definition.steps.length
        ? definition.steps[index + 1].id
        : stepId;
    final checkpoint = WorkflowCheckpoint(
      id: '${run.id}:$stepId',
      runId: run.id,
      workflowId: run.workflowId,
      resumeFromStepId: resumeFrom,
      snapshot: WorkflowRun.fromJson(run.toJson()), // deep copy
    );
    await persistence.saveCheckpoint(checkpoint);
  }

  Future<void> _persistRun(WorkflowRun run) async {
    if (run.status == WorkflowRunStatus.completed ||
        run.status == WorkflowRunStatus.failed ||
        run.status == WorkflowRunStatus.cancelled) {
      await persistence.saveRun(run);
    }
  }

  void _emit(WorkflowRun run) {
    if (!_runEvents.isClosed) {
      _runEvents.add(run);
    }
  }

  Future<void> dispose() async {
    await _runEvents.close();
    await backgroundExecutor.dispose();
  }
}
