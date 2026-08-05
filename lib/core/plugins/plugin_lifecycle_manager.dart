enum PluginStatus { registered, active, disabled, error }

class PluginMetadata {
  final String id;
  final String name;
  final String version;
  final String description;
  final PluginStatus status;
  final String? lastError;

  const PluginMetadata({
    required this.id,
    required this.name,
    required this.version,
    required this.description,
    this.status = PluginStatus.registered,
    this.lastError,
  });

  PluginMetadata copyWith({
    PluginStatus? status,
    String? lastError,
  }) {
    return PluginMetadata(
      id: id,
      name: name,
      version: version,
      description: description,
      status: status ?? this.status,
      lastError: lastError,
    );
  }
}

class PluginLifecycleManager {
  final Map<String, PluginMetadata> _plugins = {};

  void register(PluginMetadata metadata) {
    _plugins[metadata.id] = metadata;
  }

  void setStatus(String pluginId, PluginStatus status, {String? error}) {
    final current = _plugins[pluginId];
    if (current != null) {
      _plugins[pluginId] = current.copyWith(
        status: status,
        lastError: error,
      );
    }
  }

  PluginMetadata? getPlugin(String id) => _plugins[id];

  List<PluginMetadata> getAllPlugins() => _plugins.values.toList();
}
