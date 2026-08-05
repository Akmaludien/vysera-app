import '../../ai/models/ai_provider.dart';

enum ReasoningMode {
  direct,
  toolAssisted,
  multiStepPlan,
}

class ExecutionStep {
  final int stepIndex;
  final String action;
  final String description;
  final Map<String, dynamic> params;
  String status; // 'pending' | 'in_progress' | 'completed' | 'failed'
  dynamic result;

  ExecutionStep({
    required this.stepIndex,
    required this.action,
    required this.description,
    this.params = const {},
    this.status = 'pending',
    this.result,
  });

  Map<String, dynamic> toJson() => {
        'stepIndex': stepIndex,
        'action': action,
        'description': description,
        'params': params,
        'status': status,
        'result': result,
      };
}

class ExecutionPlan {
  final String objective;
  final List<String> requiredTools;
  final List<String> requiredContext;
  final AIProvider provider;
  final String model;
  final ReasoningMode reasoningMode;
  final List<ExecutionStep> executionSteps;

  const ExecutionPlan({
    required this.objective,
    this.requiredTools = const [],
    this.requiredContext = const [],
    required this.provider,
    required this.model,
    this.reasoningMode = ReasoningMode.direct,
    this.executionSteps = const [],
  });

  Map<String, dynamic> toJson() => {
        'objective': objective,
        'requiredTools': requiredTools,
        'requiredContext': requiredContext,
        'provider': provider.name,
        'model': model,
        'reasoningMode': reasoningMode.name,
        'executionSteps': executionSteps.map((e) => e.toJson()).toList(),
      };
}
