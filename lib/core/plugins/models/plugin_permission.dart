/// Foundational permission tokens that a runtime plugin can request.
///
/// These are the low-level permissions the [PluginManager] validates and the
/// future Hermes Tool Provider layer will enforce. They are intentionally
/// domain-granular so a plugin can be granted read-only or full access to a
/// Vysera domain, plus system-level access (file system, network, AI).
enum PluginPermission {
  workspaceRead('Workspace Read'),
  workspaceWrite('Workspace Write'),
  taskRead('Task Read'),
  taskWrite('Task Write'),
  notesRead('Notes Read'),
  notesWrite('Notes Write'),
  calendarRead('Calendar Read'),
  calendarWrite('Calendar Write'),
  fileSystem('File System'),
  network('Network'),
  aiExecution('AI Execution'),
  system('System');

  /// Human readable label for logging and future UI surfaces.
  final String label;

  const PluginPermission(this.label);

  /// Resolves a permission by its [name]; null when unknown.
  static PluginPermission? fromName(String name) {
    for (final permission in PluginPermission.values) {
      if (permission.name == name) return permission;
    }
    return null;
  }
}
