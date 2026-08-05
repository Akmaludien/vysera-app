import '../../contracts/ai_tool_contract.dart';
import '../../contracts/plugin_contract.dart';

class PluginToolAdapter implements AITool {
  final IPlugin plugin;

  PluginToolAdapter(this.plugin);

  @override
  String get name => 'plugin_${plugin.id}';

  @override
  String get description => plugin.description;

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'action': {'type': 'string'},
      'payload': {'type': 'object'},
    },
    'required': ['action'],
  };

  @override
  Future<Map<String, dynamic>> execute(Map<String, dynamic> arguments) async {
    final action = arguments['action'] as String? ?? 'default';
    final payload = arguments['payload'] as Map<String, dynamic>? ?? {};
    return plugin.execute(action, payload);
  }
}
