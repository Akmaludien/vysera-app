import 'agent_enums.dart';

/// A task delegated from the coordinator to a specialized agent.
class AgentTask {
  /// Unique task id.
  final String id;

  /// Objective / instruction for the agent.
  final String objective;

  /// Agent id the task is assigned to (set by the supervisor on dispatch).
  String? assignedAgentId;

  /// Input parameters.
  final Map<String, dynamic> input;

  /// Priority.
  final TaskPriority priority;

  /// Live status.
  AgentTaskStatus status;

  /// Payload produced by the agent when completed.
  dynamic result;

  /// Error message when failed.
  String? error;

  /// Confidence (0..1) reported by the agent.
  double confidence;

  /// Optional workflow step id this task originated from.
  final String? sourceStepId;

  /// Correlation id linking to a broader collaboration.
  final String? correlationId;

  /// When the task was created.
  final DateTime createdAt;

  /// When the task completed.
  DateTime? completedAt;

  AgentTask({
    required this.id,
    required this.objective,
    this.assignedAgentId,
    this.input = const {},
    this.priority = TaskPriority.normal,
    this.status = AgentTaskStatus.pending,
    this.result,
    this.error,
    this.confidence = 0.0,
    this.sourceStepId,
    this.correlationId,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isFinished =>
      status == AgentTaskStatus.completed ||
      status == AgentTaskStatus.failed ||
      status == AgentTaskStatus.cancelled;

  Map<String, dynamic> toJson() => {
        'id': id,
        'objective': objective,
        'assignedAgentId': assignedAgentId,
        'input': input,
        'priority': priority.name,
        'status': status.name,
        'result': result,
        'error': error,
        'confidence': confidence,
        'sourceStepId': sourceStepId,
        'correlationId': correlationId,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      }..removeWhere((_, v) => v == null);

  factory AgentTask.fromJson(Map<String, dynamic> json) {
    return AgentTask(
      id: json['id'] as String,
      objective: json['objective'] as String,
      assignedAgentId: json['assignedAgentId'] as String?,
      input: json['input'] as Map<String, dynamic>? ?? const {},
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => TaskPriority.normal,
      ),
      status: AgentTaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AgentTaskStatus.pending,
      ),
      result: json['result'],
      error: json['error'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      sourceStepId: json['sourceStepId'] as String?,
      correlationId: json['correlationId'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
    );
  }
}
