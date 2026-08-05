import 'models/workflow_definition.dart';
import 'models/workflow_execution_mode_enum.dart';
import 'models/workflow_step_definition.dart';

/// Fluent builder for [WorkflowDefinition]s.
///
/// Reduces boilerplate when defining workflows programmatically:
///
/// ```dart
/// final workflow = WorkflowBuilder('daily', 'Daily Briefing')
///   .describe('Generates a daily briefing')
///   .addStep(
///     WorkflowStepDefinition(
///       id: 'context',
///       action: 'WorkspaceContextTool',
///       description: 'Gather workspace context',
///     ),
///   )
///   .build();
/// ```
class WorkflowBuilder {
  final String id;
  final String name;
  String _description = '';
  String _version = '1.0.0';
  WorkflowExecutionMode _executionMode = WorkflowExecutionMode.sequential;
  int _maxConcurrency = 4;
  int _defaultMaxRetries = 0;
  int _defaultRetryDelayMs = 0;
  bool _persistRun = true;
  final List<WorkflowStepDefinition> _steps = [];
  final List<String> _tags = [];

  WorkflowBuilder(this.id, this.name);

  WorkflowBuilder describe(String description) {
    _description = description;
    return this;
  }

  WorkflowBuilder version(String version) {
    _version = version;
    return this;
  }

  WorkflowBuilder mode(WorkflowExecutionMode mode) {
    _executionMode = mode;
    return this;
  }

  WorkflowBuilder maxConcurrency(int value) {
    _maxConcurrency = value;
    return this;
  }

  WorkflowBuilder defaultRetries(int maxRetries, {int delayMs = 0}) {
    _defaultMaxRetries = maxRetries;
    _defaultRetryDelayMs = delayMs;
    return this;
  }

  WorkflowBuilder persistRun(bool value) {
    _persistRun = value;
    return this;
  }

  WorkflowBuilder addStep(WorkflowStepDefinition step) {
    _steps.add(step);
    return this;
  }

  WorkflowBuilder addTag(String tag) {
    _tags.add(tag);
    return this;
  }

  WorkflowDefinition build() {
    return WorkflowDefinition(
      id: id,
      name: name,
      description: _description,
      version: _version,
      executionMode: _executionMode,
      maxConcurrency: _maxConcurrency,
      defaultMaxRetries: _defaultMaxRetries,
      defaultRetryDelayMs: _defaultRetryDelayMs,
      persistRun: _persistRun,
      steps: List.unmodifiable(_steps),
      tags: List.unmodifiable(_tags),
    );
  }
}
