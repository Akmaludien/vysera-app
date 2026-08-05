import 'plugin_permission.dart';

/// Declarative metadata describing a Hermes plugin.
///
/// The manifest is the single source of truth for plugin identity,
/// capabilities (permissions) and the tools it exposes. It is immutable;
/// the [PluginRegistry] tracks the live `enabled` state and returns updated
/// manifests through [PluginManifest.copyWith].
class PluginManifest {
  /// Stable unique identifier (e.g. `workspace`, `notes`, or a marketplace id).
  final String id;

  /// Human readable plugin name.
  final String name;

  /// Short description shown in plugin listings.
  final String description;

  /// Semantic version string (e.g. `1.0.0`).
  final String version;

  /// Plugin author / vendor identifier.
  final String author;

  /// Permissions the plugin declares it needs.
  final List<PluginPermission> permissions;

  /// Names of the HermesTools this plugin exposes through the registry.
  final List<String> toolNames;

  /// Whether the plugin is enabled at install time (defaults to true).
  final bool enabled;

  const PluginManifest({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.author,
    this.permissions = const [],
    this.toolNames = const [],
    this.enabled = true,
  });

  PluginManifest copyWith({
    String? id,
    String? name,
    String? description,
    String? version,
    String? author,
    List<PluginPermission>? permissions,
    List<String>? toolNames,
    bool? enabled,
  }) {
    return PluginManifest(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      version: version ?? this.version,
      author: author ?? this.author,
      permissions: permissions ?? this.permissions,
      toolNames: toolNames ?? this.toolNames,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'version': version,
        'author': author,
        'permissions': permissions.map((p) => p.name).toList(),
        'toolNames': toolNames,
        'enabled': enabled,
      };

  factory PluginManifest.fromJson(Map<String, dynamic> json) {
    return PluginManifest(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      author: json['author'] as String? ?? 'unknown',
      permissions: (json['permissions'] as List<dynamic>? ?? const [])
          .map((e) => PluginPermission.fromName(e as String))
          .whereType<PluginPermission>()
          .toList(),
      toolNames: (json['toolNames'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      enabled: json['enabled'] as bool? ?? true,
    );
  }
}
