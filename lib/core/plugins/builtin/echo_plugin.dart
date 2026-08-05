import '../models/plugin_capability.dart';
import '../models/plugin_context.dart';
import '../models/plugin_manifest.dart';
import '../models/plugin_permission.dart';
import '../plugin.dart';
import '../plugin_tool.dart';

/// A built-in foundational example plugin: `core.echo`.
///
/// Demonstrates the Phase 40 runtime contract end-to-end:
///   * declares a manifest (capabilities, permissions, version),
///   * exposes tools (`echo`, `add`),
///   * implements lifecycle hooks (`onInitialize`, `onEnable`, `onDisable`).
///
/// This is an offline, internal plugin — no marketplace or download involved.
class EchoPlugin extends Plugin {
  @override
  PluginManifest get manifest => const PluginManifest(
        id: 'core.echo',
        name: 'Echo Plugin',
        description: 'Foundational example plugin: echo and arithmetic.',
        version: '1.0.0',
        author: 'Vysera Core',
        capabilities: [
          PluginCapability(id: 'utility', description: 'Utility tools'),
        ],
        permissions: [PluginPermission.workspaceRead],
        entryPoint: 'EchoPlugin',
      );

  bool _initialized = false;
  bool _enabled = false;

  bool get initialized => _initialized;
  bool get enabled => _enabled;

  @override
  List<PluginTool> get tools => [
        PluginTool(
          name: 'echo',
          description: 'Echoes the provided message back.',
          parameters: const {
            'message': {'type': 'string', 'required': true},
          },
          execute: (args) async =>
              {'echo': args['message'] ?? ''},
        ),
        PluginTool(
          name: 'add',
          description: 'Adds two numbers.',
          parameters: const {
            'a': {'type': 'number', 'required': true},
            'b': {'type': 'number', 'required': true},
          },
          execute: (args) async {
            final a = (args['a'] as num?)?.toDouble() ?? 0;
            final b = (args['b'] as num?)?.toDouble() ?? 0;
            return {'sum': a + b};
          },
        ),
      ];

  @override
  Future<void> onInitialize(PluginContext context) async {
    _initialized = true;
    context.logInfo('initialized');
  }

  @override
  Future<void> onEnable(PluginContext context) async {
    _enabled = true;
    context.logInfo('enabled');
  }

  @override
  Future<void> onDisable(PluginContext context) async {
    _enabled = false;
    context.logInfo('disabled');
  }

  @override
  Future<void> onUnload(PluginContext context) async {
    _initialized = false;
    _enabled = false;
  }
}
