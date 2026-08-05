import '../models/workflow_checkpoint.dart';
import '../models/workflow_definition.dart';
import '../models/workflow_run.dart';

/// Persistence interface for workflow definitions, runs, and checkpoints.
///
/// The default implementation is in-memory with full JSON serialization, so a
/// future durable backend (Isar, file, DB) can replace it without changing the
/// runtime — the runtime depends on this abstraction.
abstract class WorkflowPersistence {
  // Definitions.
  Future<void> saveDefinition(WorkflowDefinition definition);
  Future<WorkflowDefinition?> loadDefinition(String id);
  Future<List<WorkflowDefinition>> loadAllDefinitions();
  Future<void> deleteDefinition(String id);

  // Runs.
  Future<void> saveRun(WorkflowRun run);
  Future<WorkflowRun?> loadRun(String id);
  Future<List<WorkflowRun>> loadAllRuns();
  Future<void> deleteRun(String id);

  // Checkpoints.
  Future<void> saveCheckpoint(WorkflowCheckpoint checkpoint);
  Future<WorkflowCheckpoint?> loadCheckpoint(String runId);
  Future<void> deleteCheckpoint(String runId);
}

/// In-memory [WorkflowPersistence] using JSON serialization.
///
/// Runs and definitions are held in memory; the JSON serialization makes them
/// ready to persist to disk/DB in a future phase.
class InMemoryWorkflowPersistence implements WorkflowPersistence {
  final Map<String, WorkflowDefinition> _definitions = {};
  final Map<String, WorkflowRun> _runs = {};
  final Map<String, WorkflowCheckpoint> _checkpoints = {};

  @override
  Future<void> saveDefinition(WorkflowDefinition definition) async {
    _definitions[definition.id] = definition;
  }

  @override
  Future<WorkflowDefinition?> loadDefinition(String id) async =>
      _definitions[id];

  @override
  Future<List<WorkflowDefinition>> loadAllDefinitions() async =>
      _definitions.values.toList(growable: false);

  @override
  Future<void> deleteDefinition(String id) async {
    _definitions.remove(id);
  }

  @override
  Future<void> saveRun(WorkflowRun run) async {
    _runs[run.id] = run;
  }

  @override
  Future<WorkflowRun?> loadRun(String id) async => _runs[id];

  @override
  Future<List<WorkflowRun>> loadAllRuns() async =>
      _runs.values.toList(growable: false);

  @override
  Future<void> deleteRun(String id) async {
    _runs.remove(id);
  }

  @override
  Future<void> saveCheckpoint(WorkflowCheckpoint checkpoint) async {
    _checkpoints[checkpoint.runId] = checkpoint;
  }

  @override
  Future<WorkflowCheckpoint?> loadCheckpoint(String runId) async =>
      _checkpoints[runId];

  @override
  Future<void> deleteCheckpoint(String runId) async {
    _checkpoints.remove(runId);
  }
}
