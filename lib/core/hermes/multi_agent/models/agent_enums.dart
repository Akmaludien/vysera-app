/// The role of an agent in the multi-agent system.
///
/// Each role has a distinct specialization; the Coordinator routes work to the
/// appropriate role and supervises the collaboration.
enum AgentRole {
  /// Decomposes complex requests into plans and delegates tasks.
  coordinator,

  /// Breaks objectives into actionable steps / plans.
  planner,

  /// Executes tool calls and workflow steps.
  executor,

  /// Gathers information from tools, knowledge graph, and memory.
  researcher,

  /// Reviews outputs for quality, correctness, and consistency.
  reviewer,

  /// Persists, retrieves, and manages memories / shared context.
  memory,

  /// Generic fallback agent.
  general,
}

/// Lifecycle state of an agent.
enum AgentStatus {
  /// Created but not started.
  idle,

  /// Initializing (loading resources).
  initializing,

  /// Ready to accept tasks.
  ready,

  /// Currently processing a task.
  busy,

  /// Temporarily paused.
  paused,

  /// Shut down / not available.
  stopped,

  /// Encountered a fatal error.
  failed,
}

/// Priority of a delegated task.
enum TaskPriority {
  low,
  normal,
  high,
  urgent,
}

/// Status of a delegated task.
enum AgentTaskStatus {
  pending,
  assigned,
  inProgress,
  completed,
  failed,
  cancelled,
  needsReview,
}

/// Strategy used to reach consensus among agents.
enum ConsensusStrategy {
  /// Majority vote among agent responses.
  majority,

  /// Unanimous agreement required.
  unanimous,

  /// Weighted vote (each agent has a confidence weight).
  weighted,

  /// Coordinator decides after hearing all agents.
  coordinatorDecides,
}
