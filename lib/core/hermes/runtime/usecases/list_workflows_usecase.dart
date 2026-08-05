import '../models/workflow_definition.dart';
import '../workflow_runtime.dart';

/// Lists all registered workflow definitions.
class ListWorkflowsUseCase {
  final WorkflowRuntime runtime;

  ListWorkflowsUseCase(this.runtime);

  List<WorkflowDefinition> execute() => runtime.definitions;
}
