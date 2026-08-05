/// Hermes Multi-Agent Collaboration (Phase 39).
///
/// A multi-agent orchestration layer on top of the Hermes Runtime, Plugin
/// System, Memory System, Knowledge Graph, MCP Client, and Workflow Engine:
/// specialized agents, agent registry, task delegation, inter-agent messaging,
/// shared context, conflict resolution, consensus strategy, execution
/// supervision, and agent lifecycle management.
library;

export 'agents/coordinator_agent.dart';
export 'agents/executor_agent.dart';
export 'agents/hermes_agent.dart';
export 'agents/memory_agent.dart';
export 'agents/planner_agent.dart';
export 'agents/researcher_agent.dart';
export 'agents/reviewer_agent.dart';
export 'conflict/conflict_resolver.dart';
export 'consensus/consensus_engine.dart';
export 'coordinator/multi_agent_coordinator.dart';
export 'messaging/agent_message_bus.dart';
export 'models/agent_descriptor.dart';
export 'models/agent_enums.dart';
export 'models/agent_message.dart';
export 'models/agent_response.dart';
export 'models/agent_task.dart';
export 'models/collaboration_result.dart';
export 'models/consensus_models.dart';
export 'models/multi_agent_exception.dart';
export 'models/shared_context.dart';
export 'providers/multi_agent_providers.dart';
export 'registry/agent_registry.dart';
export 'service/multi_agent_service.dart';
export 'supervision/execution_supervisor.dart';
export 'usecases/collaborate_usecase.dart';
export 'usecases/delegate_agent_task_usecase.dart';
export 'usecases/list_agents_usecase.dart';
export 'usecases/register_agent_usecase.dart';
export 'usecases/send_agent_message_usecase.dart';
export 'usecases/set_agent_lifecycle_usecase.dart';
