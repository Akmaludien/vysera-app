import '../models/agent_descriptor.dart';
import '../models/agent_enums.dart';
import '../models/agent_response.dart';
import '../models/agent_task.dart';
import '../models/shared_context.dart';
import 'hermes_agent.dart';

/// Reviewer agent — reviews outputs for quality, correctness, and consistency.
///
/// Evaluates the payload in a task (or the shared context) against simple
/// quality heuristics: non-empty, structured, contains expected keys, length.
/// Produces a verdict (`approved` / `changesRequested`) and feedback.
class ReviewerAgent extends HermesAgent {
  ReviewerAgent()
      : super(AgentDescriptor(
          id: 'reviewer',
          name: 'Reviewer Agent',
          role: AgentRole.reviewer,
          description:
              'Reviews agent outputs for quality, correctness, and consistency.',
          capabilities: const ['review', 'quality', 'consistency'],
        ));

  @override
  Future<AgentResponse> process(
    AgentTask task, {
    SharedContext? context,
  }) {
    return guardBusy(() async {
      final target = task.input['target'] ??
          context?.get('executor_result_${task.correlationId}') ??
          task.input['value'];
      final expectedKeys = (task.input['expectedKeys'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList();

      final issues = <String>[];
      if (target == null) {
        issues.add('target is null');
      } else if (target is String && target.trim().isEmpty) {
        issues.add('target is empty');
      }

      if (target is Map) {
        for (final key in expectedKeys) {
          if (target[key] == null) {
            issues.add('missing key: $key');
          }
        }
      }

      final approved = issues.isEmpty;
      final review = {
        'verdict': approved ? 'approved' : 'changesRequested',
        'issues': issues,
        'reviewedTarget': target,
      };

      context?.set('review_${task.id}', review);
      context?.record('reviewer ${approved ? 'approved' : 'requested changes'}');

      return AgentResponse(
        agentId: id,
        role: role,
        success: approved,
        data: review,
        confidence: approved ? 0.9 : 0.6,
        correlationId: task.correlationId,
      );
    });
  }
}
