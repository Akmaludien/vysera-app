/// How a step's result feeds into subsequent steps.
enum WorkflowStepType {
  /// A single tool invocation.
  tool,

  /// A group of steps executed in parallel (fan-out).
  parallel,

  /// A conditional branch (if/else based on a condition expression).
  condition,

  /// An LLM call (prompt to the gateway).
  llm,
}

/// Declarative definition of a single workflow step.
class WorkflowStepDefinition {
  /// Stable step id within the workflow.
  final String id;

  /// What this step does (tool name, group id, condition, or prompt).
  final String action;

  /// Human-readable description.
  final String description;

  /// Step type (tool / parallel / condition / llm).
  final WorkflowStepType type;

  /// Tool arguments (for `tool` steps).
  final Map<String, dynamic> params;

  /// Whether this step can run in parallel with independent siblings.
  final bool parallelizable;

  /// Retry policy for this step (overrides the workflow default).
  final int maxRetries;

  /// Delay between retries (ms).
  final int retryDelayMs;

  /// For `parallel` steps: the child step ids to fan out.
  final List<String> children;

  /// For `condition` steps: mapping from branch name → next step id.
  final Map<String, String> branches;

  /// Whether a failure in this step should fail the whole run.
  final bool critical;

  /// Whether this step requires the previous step's output as input
  /// (`tool chaining`: previous result is injected into params as
  /// `{ 'previousOutput': ... }`).
  final bool chainFromPrevious;

  const WorkflowStepDefinition({
    required this.id,
    required this.action,
    required this.description,
    this.type = WorkflowStepType.tool,
    this.params = const {},
    this.parallelizable = false,
    this.maxRetries = 0,
    this.retryDelayMs = 0,
    this.children = const [],
    this.branches = const {},
    this.critical = true,
    this.chainFromPrevious = false,
  });

  WorkflowStepDefinition copyWith({
    String? id,
    String? action,
    String? description,
    WorkflowStepType? type,
    Map<String, dynamic>? params,
    bool? parallelizable,
    int? maxRetries,
    int? retryDelayMs,
    List<String>? children,
    Map<String, String>? branches,
    bool? critical,
    bool? chainFromPrevious,
  }) {
    return WorkflowStepDefinition(
      id: id ?? this.id,
      action: action ?? this.action,
      description: description ?? this.description,
      type: type ?? this.type,
      params: params ?? this.params,
      parallelizable: parallelizable ?? this.parallelizable,
      maxRetries: maxRetries ?? this.maxRetries,
      retryDelayMs: retryDelayMs ?? this.retryDelayMs,
      children: children ?? this.children,
      branches: branches ?? this.branches,
      critical: critical ?? this.critical,
      chainFromPrevious: chainFromPrevious ?? this.chainFromPrevious,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'description': description,
        'type': type.name,
        'params': params,
        'parallelizable': parallelizable,
        'maxRetries': maxRetries,
        'retryDelayMs': retryDelayMs,
        'children': children,
        'branches': branches,
        'critical': critical,
        'chainFromPrevious': chainFromPrevious,
      };

  factory WorkflowStepDefinition.fromJson(Map<String, dynamic> json) {
    return WorkflowStepDefinition(
      id: json['id'] as String,
      action: json['action'] as String,
      description: json['description'] as String? ?? '',
      type: WorkflowStepType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WorkflowStepType.tool,
      ),
      params: json['params'] as Map<String, dynamic>? ?? const {},
      parallelizable: json['parallelizable'] as bool? ?? false,
      maxRetries: json['maxRetries'] as int? ?? 0,
      retryDelayMs: json['retryDelayMs'] as int? ?? 0,
      children: (json['children'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      branches: (json['branches'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, v.toString())),
      critical: json['critical'] as bool? ?? true,
      chainFromPrevious: json['chainFromPrevious'] as bool? ?? false,
    );
  }
}
