/// Base exception for all plugin subsystem errors.
class PluginException implements Exception {
  final String message;
  final String? pluginId;
  final String? toolName;

  const PluginException(this.message, {this.pluginId, this.toolName});

  @override
  String toString() {
    final context = <String>[
      if (pluginId != null) 'plugin=$pluginId',
      if (toolName != null) 'tool=$toolName',
    ].join(', ');
    return 'PluginException($context): $message';
  }
}

/// Thrown when an operation references a plugin id that is not registered.
class PluginNotFoundException extends PluginException {
  const PluginNotFoundException(String pluginId)
      : super('Plugin not found: $pluginId', pluginId: pluginId);
}

/// Thrown when registering a plugin whose id is already registered.
class PluginAlreadyRegisteredException extends PluginException {
  const PluginAlreadyRegisteredException(String pluginId)
      : super('Plugin already registered: $pluginId', pluginId: pluginId);
}

/// Thrown when a tool name cannot be resolved to a registered, enabled plugin.
class PluginToolNotFoundException extends PluginException {
  const PluginToolNotFoundException(String toolName)
      : super('Tool not found in any enabled plugin: $toolName', toolName: toolName);
}

/// Thrown when a tool is invoked on a plugin that is currently disabled.
class PluginDisabledException extends PluginException {
  const PluginDisabledException(String pluginId)
      : super('Plugin is disabled: $pluginId', pluginId: pluginId);
}

/// Thrown when a plugin tries to use a permission it was not granted.
class PermissionDeniedException extends PluginException {
  const PermissionDeniedException(String toolName)
      : super('Plugin does not hold the permission required by tool: $toolName',
            toolName: toolName);
}

/// Thrown when a tool's [execute] throws (only used by callers that opt into
/// throwing; the executor itself returns a failed [PluginExecutionResult]).
class PluginExecutionException extends PluginException {
  const PluginExecutionException(String toolName, String reason)
      : super('Tool execution failed ($toolName): $reason', toolName: toolName);
}
