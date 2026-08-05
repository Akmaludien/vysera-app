/// Permission tokens that a Hermes plugin can request in its manifest and
/// that the [PluginExecutor] enforces before dispatching a tool call.
///
/// The permission system is intentionally granular per domain so that a
/// plugin (or a future marketplace install) can be granted read-only or
/// full read/write access to a specific Vysera domain, plus AI execution.
enum PluginPermission {
  workspaceRead('Workspace Read'),
  workspaceWrite('Workspace Write'),
  taskRead('Task Read'),
  taskWrite('Task Write'),
  notesRead('Notes Read'),
  notesWrite('Notes Write'),
  calendarRead('Calendar Read'),
  calendarWrite('Calendar Write'),
  aiExecution('AI Execution');

  /// Human readable label used for logging and future UI surfaces.
  final String label;

  const PluginPermission(this.label);

  /// Resolves a permission by its [name]; falls back to null when unknown.
  static PluginPermission? fromName(String name) {
    for (final permission in PluginPermission.values) {
      if (permission.name == name) return permission;
    }
    return null;
  }
}
