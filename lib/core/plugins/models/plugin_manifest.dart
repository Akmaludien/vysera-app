import 'plugin_capability.dart';
import 'plugin_permission.dart';

/// Declarative manifest of a runtime plugin.
///
/// This is the foundational manifest of the Plugin Runtime
/// (`lib/core/plugins`), separate from the Hermes plugin manifest
/// (`lib/core/hermes/plugins`). It carries identity, versioning, declared
/// capabilities/permissions, and dependency declarations. The [PluginManager]
/// validates it before a plugin is loaded.
class PluginManifest {
  /// Stable unique plugin id (e.g. `core.search`).
  final String id;

  /// Human readable plugin name.
  final String name;

  /// Short description.
  final String description;

  /// Semantic version string (e.g. `1.2.0`).
  final String version;

  /// Plugin author / vendor.
  final String author;

  /// Capabilities the plugin provides.
  final List<PluginCapability> capabilities;

  /// Permissions the plugin requests.
  final List<PluginPermission> permissions;

  /// Ids of plugins this plugin depends on (dependencies must be present and
  /// enabled before this plugin can be enabled).
  final List<String> dependencies;

  /// Plugins that must NOT be present alongside this one (conflicts).
  final List<String> conflicts;

  /// Entry point / factory key the [PluginLoader] uses to construct the
  /// plugin instance (e.g. the class name or a registered factory id).
  final String entryPoint;

  /// Optional build / SDK compatibility marker (e.g. `hermes` or `1.x`).
  final String? runtime;

  const PluginManifest({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.author,
    this.capabilities = const [],
    this.permissions = const [],
    this.dependencies = const [],
    this.conflicts = const [],
    this.entryPoint = 'default',
    this.runtime,
  });

  /// Whether this plugin declares a dependency on [pluginId].
  bool dependsOn(String pluginId) => dependencies.contains(pluginId);

  /// Whether this plugin conflicts with [pluginId].
  bool conflictsWith(String pluginId) => conflicts.contains(pluginId);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'version': version,
        'author': author,
        'capabilities': capabilities.map((c) => c.toJson()).toList(),
        'permissions': permissions.map((p) => p.name).toList(),
        'dependencies': dependencies,
        'conflicts': conflicts,
        'entryPoint': entryPoint,
        'runtime': runtime,
      }..removeWhere((_, v) => v == null);

  factory PluginManifest.fromJson(Map<String, dynamic> json) {
    return PluginManifest(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      author: json['author'] as String? ?? 'unknown',
      capabilities: (json['capabilities'] as List<dynamic>? ?? const [])
          .map((e) => PluginCapability.fromJson(
              (e as Map).cast<String, dynamic>()))
          .toList(),
      permissions: (json['permissions'] as List<dynamic>? ?? const [])
          .map((e) => PluginPermission.fromName(e as String))
          .whereType<PluginPermission>()
          .toList(),
      dependencies: (json['dependencies'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      conflicts: (json['conflicts'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      entryPoint: json['entryPoint'] as String? ?? 'default',
      runtime: json['runtime'] as String?,
    );
  }
}
