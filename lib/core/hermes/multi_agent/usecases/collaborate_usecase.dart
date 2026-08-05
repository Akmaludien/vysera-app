import '../models/agent_enums.dart';
import '../models/collaboration_result.dart';
import '../service/multi_agent_service.dart';

/// Runs a multi-agent collaboration for a request.
class CollaborateUseCase {
  final MultiAgentService service;

  CollaborateUseCase(this.service);

  Future<CollaborationResult> execute(
    String request, {
    List<AgentRole> roles = const [],
    ConsensusStrategy? consensusStrategy,
    Map<String, dynamic> initialFacts = const {},
  }) {
    return service.collaborate(
      request: request,
      roles: roles,
      consensusStrategy: consensusStrategy,
      initialFacts: initialFacts,
    );
  }
}
