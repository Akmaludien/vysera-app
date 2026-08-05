import 'plugin_tool.dart';

/// Interface that lets Hermes consume runtime plugins as a Tool Provider.
///
/// The foundational Plugin Runtime implements this interface (see
/// [PluginRuntime]). Hermes can later adapt it into its own tool registry
/// without knowing plugin internals — it only needs a stable list of tools and
/// a way to invoke them by name. This is the *prepared interface*; Phase 40
/// does not wire Hermes to it yet.
abstract class ToolProvider {
  /// All tools currently available (from enabled plugins).
  List<PluginTool> get tools;

  /// Invokes a tool by its runtime name (`pluginId.toolName`).
  ///
  /// Throws when the tool is unknown or its plugin is disabled.
  Future<dynamic> invokeTool(String toolName, Map<String, dynamic> args);

  /// Whether a tool with [toolName] is available.
  bool hasTool(String toolName);
}
