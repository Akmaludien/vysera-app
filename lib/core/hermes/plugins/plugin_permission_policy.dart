import 'models/plugin_permission.dart';

/// Maps each HermesTool name to the [PluginPermission]s required to run it.
///
/// The executor consults this policy before dispatching a tool call: the
/// owning plugin's manifest permissions must contain every required
/// permission, otherwise the call is rejected with
/// [PluginExecutionErrorType.permissionDenied].
class PluginPermissionPolicy {
  final Map<String, List<PluginPermission>> requiredPermissions;

  const PluginPermissionPolicy(this.requiredPermissions);

  /// Permissions required to execute [toolName] (empty = no restriction).
  List<PluginPermission> requiredFor(String toolName) =>
      requiredPermissions[toolName] ?? const <PluginPermission>[];
}

/// Permission policy for the six builtin plugins.
const builtinPluginPermissionPolicy = PluginPermissionPolicy({
  'WorkspaceContextTool': [PluginPermission.workspaceRead],
  'SearchWorkspaceTool': [PluginPermission.workspaceRead],
  'CreateTaskTool': [PluginPermission.taskWrite],
  'CreateNoteTool': [PluginPermission.notesWrite],
  'SummarizeNotesTool': [PluginPermission.notesRead],
  'CreateCalendarEventTool': [PluginPermission.calendarWrite],
  'AnalyzeWorkspaceTool': [PluginPermission.workspaceRead],
});
