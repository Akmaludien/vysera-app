/// Base exception for the foundational Plugin Runtime (`lib/core/plugins`).
///
/// This is distinct from the Hermes plugin exception
/// (`lib/core/hermes/plugins/models/plugin_exception.dart`); the two subsystems
/// are independent and never import each other.
class PluginException implements Exception {
  final String message;
  final String? pluginId;

  const PluginException(this.message, {this.pluginId});

  @override
  String toString() =>
      pluginId == null ? 'PluginException: $message' : 'PluginException($pluginId): $message';
}

/// Thrown when a plugin id is not present in the registry.
class PluginNotFoundRuntimeException extends PluginException {
  const PluginNotFoundRuntimeException(String pluginId)
      : super('Plugin not found: $pluginId', pluginId: pluginId);
}

/// Thrown when installing/registering a plugin whose id is already present
/// (duplicate detection).
class PluginDuplicateRuntimeException extends PluginException {
  const PluginDuplicateRuntimeException(String pluginId)
      : super('Plugin already installed: $pluginId', pluginId: pluginId);
}

/// Thrown when a plugin manifest is invalid (missing id, bad version, etc.).
class PluginManifestValidationException extends PluginException {
  const PluginManifestValidationException(String pluginId, String reason)
      : super('Invalid manifest for "$pluginId": $reason', pluginId: pluginId);
}

/// Thrown when a dependency of a plugin is missing or disabled.
class PluginDependencyException extends PluginException {
  const PluginDependencyException(String pluginId, String missingDependency)
      : super(
            'Plugin "$pluginId" requires missing dependency "$missingDependency"',
            pluginId: pluginId);
}

/// Thrown when a plugin conflicts with an installed plugin.
class PluginConflictException extends PluginException {
  const PluginConflictException(String pluginId, String conflictingPlugin)
      : super(
            'Plugin "$pluginId" conflicts with "$conflictingPlugin"',
            pluginId: pluginId);
}

/// Thrown when a plugin is not in the state required for an operation.
class PluginStateException extends PluginException {
  const PluginStateException(String pluginId, String expected, String actual)
      : super(
            'Plugin "$pluginId" expected state $expected but was $actual',
            pluginId: pluginId);
}

/// Thrown when a lifecycle transition hook fails.
class PluginLifecycleException extends PluginException {
  const PluginLifecycleException(String pluginId, String operation, String reason)
      : super(
            'Lifecycle "$operation" failed for "$pluginId": $reason',
            pluginId: pluginId);
}

/// Thrown when the loader cannot construct a plugin from a manifest.
class PluginLoadException extends PluginException {
  const PluginLoadException(String pluginId, String reason)
      : super('Failed to load plugin "$pluginId": $reason', pluginId: pluginId);
}
