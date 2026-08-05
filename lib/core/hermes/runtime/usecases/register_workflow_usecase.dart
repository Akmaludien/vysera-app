import '../models/workflow_definition.dart';
import '../workflow_runtime.dart';

/// Registers a workflow definition with the runtime.
class RegisterWorkflowUseCase {
  final WorkflowRuntime runtime;

  RegisterWorkflowUseCase(this.runtime);

  Future<void> execute(WorkflowDefinition definition, {bool persist = true}) {
    return runtime.registerWorkflow(definition, persist: persist);
  }
}
