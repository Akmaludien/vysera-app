/// Execution mode for a workflow (how steps run).
enum WorkflowExecutionMode {
  /// Steps run sequentially, one after another.
  sequential,

  /// Independent steps run in parallel where possible.
  parallel,

  /// Steps run in parallel, bounded by a concurrency limit.
  boundedParallel,
}
