import 'workflow_execution_mode_enum.dart';
import 'workflow_step_definition.dart';

/// Declarative definition of a workflow.
///
/// A workflow is a named, versioned collection of [WorkflowStepDefinition]s
/// with an execution mode (sequential / parallel / boundedParallel). Workflow
/// definitions are immutable and can be registered with the runtime and
/// persisted for reuse.
class WorkflowDefinition {
  /// Stable unique workflow id (e.g. `daily-briefing`, `project-kickoff`).
  final String id;

  /// Human-readable name.
  final String name;

  /// Short description.
  final String description;

  /// Version string (e.g. `1.0.0`).
  final String version;

  /// How the steps execute.
  final WorkflowExecutionMode executionMode;

  /// Max concurrent steps for `boundedParallel`.
  final int maxConcurrency;

  /// Default retry policy applied to steps that don't override it.
  final int defaultMaxRetries;

  /// Default delay between retries (ms).
  final int defaultRetryDelayMs;

  /// Whether the run should be persisted after completion.
  final bool persistRun;

  /// Ordered step definitions.
  final List<WorkflowStepDefinition> steps;

  /// Optional tags for discovery.
  final List<String> tags;

  const WorkflowDefinition({
    required this.id,
    required this.name,
    required this.description,
    this.version = '1.0.0',
    this.executionMode = WorkflowExecutionMode.sequential,
    this.maxConcurrency = 4,
    this.defaultMaxRetries = 0,
    this.defaultRetryDelayMs = 0,
    this.persistRun = true,
    this.steps = const [],
    this.tags = const [],
  });

  WorkflowStepDefinition? stepById(String stepId) {
    for (final step in steps) {
      if (step.id == stepId) return step;
    }
    return null;
  }

  WorkflowDefinition copyWith({
    String? id,
    String? name,
    String? description,
    String? version,
    WorkflowExecutionMode? executionMode,
    int? maxConcurrency,
    int? defaultMaxRetries,
    int? defaultRetryDelayMs,
    bool? persistRun,
    List<WorkflowStepDefinition>? steps,
    List<String>? tags,
  }) {
    return WorkflowDefinition(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      version: version ?? this.version,
      executionMode: executionMode ?? this.executionMode,
      maxConcurrency: maxConcurrency ?? this.maxConcurrency,
      defaultMaxRetries: defaultMaxRetries ?? this.defaultMaxRetries,
      defaultRetryDelayMs: defaultRetryDelayMs ?? this.defaultRetryDelayMs,
      persistRun: persistRun ?? this.persistRun,
      steps: steps ?? this.steps,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'version': version,
        'executionMode': executionMode.name,
        'maxConcurrency': maxConcurrency,
        'defaultMaxRetries': defaultMaxRetries,
        'defaultRetryDelayMs': defaultRetryDelayMs,
        'persistRun': persistRun,
        'steps': steps.map((s) => s.toJson()).toList(),
        'tags': tags,
      };

  factory WorkflowDefinition.fromJson(Map<String, dynamic> json) {
    return WorkflowDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      executionMode: WorkflowExecutionMode.values.firstWhere(
        (e) => e.name == json['executionMode'],
        orElse: () => WorkflowExecutionMode.sequential,
      ),
      maxConcurrency: json['maxConcurrency'] as int? ?? 4,
      defaultMaxRetries: json['defaultMaxRetries'] as int? ?? 0,
      defaultRetryDelayMs: json['defaultRetryDelayMs'] as int? ?? 0,
      persistRun: json['persistRun'] as bool? ?? true,
      steps: (json['steps'] as List<dynamic>? ?? const [])
          .map((e) => WorkflowStepDefinition.fromJson(e as Map<String, dynamic>))
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }
}
