import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/contracts/plugin_contract.dart';
import 'package:vysera/core/plugins/plugin_lifecycle_manager.dart';
import 'package:vysera/core/plugins/isolate_plugin_sandbox.dart';
import 'package:vysera/core/plugins/plugin_loader.dart';

class TestMockPlugin implements IPlugin {
  @override
  String get id => 'plugin_test_1';
  @override
  String get name => 'Test Calculator Plugin';
  @override
  String get version => '1.0.0';
  @override
  String get description => 'A sample internal plugin for testing';

  bool isEnabled = false;

  @override
  Future<void> onEnable() async {
    isEnabled = true;
  }

  @override
  Future<void> onDisable() async {
    isEnabled = false;
  }

  @override
  Future<Map<String, dynamic>> execute(String action, Map<String, dynamic> payload) async {
    if (action == 'fail') {
      throw Exception('Simulated Plugin Error');
    }
    return {'result': 'success_action_$action'};
  }
}

void main() {
  group('Phase 40 Plugin Loader & Sandbox Unit Tests', () {
    late PluginLifecycleManager lifecycleManager;
    late IsolatePluginSandbox sandbox;
    late PluginLoader loader;
    late TestMockPlugin mockPlugin;

    setUp(() {
      lifecycleManager = PluginLifecycleManager();
      sandbox = IsolatePluginSandbox();
      loader = PluginLoader(
        lifecycleManager: lifecycleManager,
        sandbox: sandbox,
      );
      mockPlugin = TestMockPlugin();
    });

    test('PluginLoader registers and enables internal plugin', () async {
      await loader.registerAndEnable(mockPlugin);
      expect(mockPlugin.isEnabled, equals(true));

      final meta = lifecycleManager.getPlugin(mockPlugin.id);
      expect(meta, isNotNull);
      expect(meta!.status, equals(PluginStatus.active));
    });

    test('IsolatePluginSandbox catches error without crashing host application', () async {
      await loader.registerAndEnable(mockPlugin);

      final result = await loader.executeAction(mockPlugin.id, 'fail', {});
      expect(result['success'], equals(false));
      expect(result['error'].contains('Simulated Plugin Error'), equals(true));
    });
  });
}
