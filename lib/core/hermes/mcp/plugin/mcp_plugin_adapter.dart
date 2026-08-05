import '../../plugins/hermes_plugin.dart';
import '../../plugins/models/plugin_manifest.dart';
import '../../plugins/models/plugin_permission.dart';
import '../../tools/hermes_tool_interface.dart';
import '../models/mcp_server_definition.dart';
import '../models/mcp_tool.dart';
import '../server/mcp_session_manager.dart';

/// A HermesTool that delegates execution to an MCP server tool.
///
/// The tool name is namespaced with the server id (`<serverId>_<toolName>`)
/// so tools from different MCP servers cannot collide in the flat
/// [PluginRegistry] tool namespace. Execution is lazy: the first call ensures
/// the session is connected, then invokes `tools/call` on the server.
class McpHermesTool implements HermesTool {
  final McpTool mcpTool;
  final McpSessionManager sessionManager;
  final String serverId;

  McpHermesTool({
    required this.mcpTool,
    required this.sessionManager,
    required this.serverId,
  });

  /// Namespaced, collision-free tool name.
  @override
  String get name => '${serverId}_${mcpTool.name}';

  @override
  String get description =>
      '[MCP:$serverId] ${mcpTool.description.isEmpty ? mcpTool.name : mcpTool.description}';

  /// Human-readable parameter map derived from the JSON Schema inputSchema.
  @override
  Map<String, dynamic> get parameters {
    final schema = mcpTool.inputSchema;
    final properties =
        schema['properties'] as Map<String, dynamic>? ?? const {};
    final required = (schema['required'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toSet();

    final result = <String, dynamic>{};
    for (final entry in properties.entries) {
      final prop = entry.value as Map<String, dynamic>? ?? const {};
      final type = prop['type'] as String? ?? 'any';
      final description = prop['description'] as String? ?? '';
      final req = required.contains(entry.key) ? '' : '?';
      result[entry.key] = description.isNotEmpty
          ? '$type$req ($description)'
          : '$type$req';
    }
    return result;
  }

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    // Lazy connect on first use.
    if (!sessionManager.isConnected(serverId)) {
      await sessionManager.connect(serverId);
    }
    final client = sessionManager.clientFor(serverId);
    final result = await client.callTool(
      mcpTool.name,
      arguments: args,
    );
    return result.toJson();
  }
}

/// A [HermesPlugin] that exposes the tools of a single MCP server.
///
/// This is the integration point that makes external MCP tools "additional
/// plugins through the existing Plugin System": an MCP server is registered
/// into the [PluginRegistry] as a normal HermesPlugin whose tools are
/// [McpHermesTool] bridges. The registry and executor remain completely
/// unaware of MCP.
class McpPlugin implements HermesPlugin {
  final McpServerDefinition definition;
  final McpSessionManager sessionManager;
  final List<McpHermesTool> _tools;

  McpPlugin({
    required this.definition,
    required this.sessionManager,
    List<McpHermesTool> tools = const [],
  }) : _tools = List.of(tools);

  /// Stable plugin id, namespaced so it cannot collide with builtins.
  String get serverId => definition.id;

  @override
  String get id => 'mcp_${definition.id}';

  @override
  bool get enabled => definition.enabled;

  @override
  PluginManifest get manifest => PluginManifest(
        id: id,
        name: 'MCP: ${definition.name}',
        description:
            'External MCP server "${definition.name}" exposed as a Hermes plugin '
            '(${_tools.length} tools).',
        version: definition.clientVersion,
        author: 'MCP',
        permissions: const [PluginPermission.aiExecution],
        toolNames: _tools.map((t) => t.name).toList(),
        enabled: definition.enabled,
      );

  @override
  List<HermesTool> get tools => List.unmodifiable(_tools);

  /// Connects to the server and refreshes the tool list (warm-up hook called
  /// by [PluginRegistry.initializeAll]).
  @override
  Future<void> initialize() async {
    if (!sessionManager.isConnected(serverId)) {
      await sessionManager.connect(serverId);
    }
  }

  /// Disconnects the MCP session when the plugin is unregistered/shutdown.
  @override
  Future<void> dispose() async {
    await sessionManager.disconnect(serverId);
  }
}
