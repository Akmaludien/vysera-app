import '../contracts/plugin_contract.dart';

class IsolatePluginSandbox {
  /// Safely execute plugin action inside a sandboxed boundary.
  /// If plugin throws an unhandled error, the sandbox catches it and prevents host app crash.
  Future<Map<String, dynamic>> executeSandboxed({
    required IPlugin plugin,
    required String action,
    Map<String, dynamic> payload = const {},
  }) async {
    try {
      final result = await plugin.execute(action, payload);
      return {
        'success': true,
        'pluginId': plugin.id,
        'data': result,
      };
    } catch (e) {
      return {
        'success': false,
        'pluginId': plugin.id,
        'error': e.toString(),
      };
    }
  }
}
