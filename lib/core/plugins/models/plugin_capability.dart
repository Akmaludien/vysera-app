/// A named, typed capability a runtime plugin can advertise.
///
/// Capabilities are coarser than permissions: they describe *what the plugin
/// does* (e.g. `search`, `scheduler`, `knowledge`) rather than *what it may
/// touch*. The [PluginManager] exposes them via metadata; future tool
/// providers can route tools by capability.
class PluginCapability {
  /// Stable capability id (e.g. `search`, `scheduler`).
  final String id;

  /// Human readable description of the capability.
  final String description;

  const PluginCapability({
    required this.id,
    this.description = '',
  });

  @override
  bool operator ==(Object other) =>
      other is PluginCapability && other.id == id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
      };

  factory PluginCapability.fromJson(Map<String, dynamic> json) {
    return PluginCapability(
      id: json['id'] as String,
      description: json['description'] as String? ?? '',
    );
  }
}
