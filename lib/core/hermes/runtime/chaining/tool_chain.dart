import '../models/workflow_step_definition.dart';

/// Chains tool outputs into subsequent step parameters.
///
/// Tool chaining is the mechanism by which the output of one step becomes the
/// input of the next. When a step has [WorkflowStepDefinition.chainFromPrevious]
/// set, the previous step's result is injected into the step's params under a
/// well-known key (`previousOutput`), and optionally mapped onto named params.
class ToolChain {
  /// Key under which the previous output is injected.
  static const previousOutputKey = 'previousOutput';

  /// Key under which all prior step outputs are available.
  static const stepOutputsKey = 'stepOutputs';

  /// Builds effective parameters for [step] given the ordered map of prior
  /// step outputs.
  ///
  /// [previousOutput] is the output of the immediately preceding step (used
  /// for `chainFromPrevious`). [stepOutputs] maps stepId → output for all
  /// completed steps, enabling references to any earlier step.
  Map<String, dynamic> buildParams(
    WorkflowStepDefinition step,
    Map<String, dynamic> previousOutput,
    Map<String, dynamic> stepOutputs,
  ) {
    final params = Map<String, dynamic>.from(step.params);

    if (step.chainFromPrevious) {
      params[previousOutputKey] = previousOutput;
    }

    // Expose all step outputs for reference (always available; cheap).
    params[stepOutputsKey] = stepOutputs;

    // If the step defines a `$from` mapping in params like
    // `{ '$from': 'stepId', 'target': 'field' }`, copy that step's output.
    final fromRef = params['\$from'];
    if (fromRef is String && stepOutputs.containsKey(fromRef)) {
      params.remove('\$from');
      params['value'] = stepOutputs[fromRef];
    }

    return params;
  }

  /// Extracts a scalar value from a tool result for use as an input param.
  ///
  /// Supports map results (`{'id': ..., 'status': ...}`), lists, and scalars.
  static dynamic extractValue(dynamic result, String field) {
    if (result is Map) {
      return result[field];
    }
    if (result is List && field == 'first') {
      return result.isNotEmpty ? result.first : null;
    }
    return result;
  }
}
