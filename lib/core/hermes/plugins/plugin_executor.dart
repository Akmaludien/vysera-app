import 'plugin_permission_policy.dart';
import 'plugin_registry.dart';
import 'models/plugin_execution_log.dart';
import 'models/plugin_execution_result.dart';
import 'models/plugin_exception.dart';
import 'models/plugin_manifest.dart';
import 'models/plugin_permission.dart';

/// Executes HermesTools exclusively through the plugin system.
///
/// Responsibilities:
///   * **Discovery** — tools are resolved via [PluginRegistry.findTool]; no
///     tool is ever instantiated here or by callers.
///   * **Permission checking** — before execution, the owning plugin's
///     manifest permissions are validated against [PluginPermissionPolicy].
///   * **Execution timing** — every call is timed and the duration recorded.
///   * **Execution logging** — every call (success or failure) appends a
///     [PluginExecutionLog] to the in-memory audit trail.
///   * **Isolated error handling** — tool failures are captured in a
///     [PluginExecutionResult] instead of being rethrown; callers can inspect
///     `success` / `error` / `errorType`.
class PluginExecutor {
  final PluginRegistry registry;
  final PluginPermissionPolicy permissionPolicy;
  final List<PluginExecutionLog> _executionLogs = [];

  PluginExecutor({
    required this.registry,
    this.permissionPolicy = const PluginPermissionPolicy({}),
  });

  /// Snapshot of the execution audit trail (newest first).
  List<PluginExecutionLog> get executionLogs =>
      List.unmodifiable(_executionLogs.reversed);

  /// Executes [toolName] with [args] through the plugin system.
  ///
  /// Never throws for tool failures — returns a [PluginExecutionResult] with
  /// `success == false` and a classified [PluginExecutionErrorType]. Only
  /// truly unexpected executor-level bugs propagate.
  Future<PluginExecutionResult> execute(
    String toolName,
    Map<String, dynamic> args,
  ) async {
    final startedAt = DateTime.now();

    // 1. Discovery: find the tool and its owning plugin.
    final tool = registry.findTool(toolName);
    if (tool == null) {
      return _fail(
        PluginExecutionResult(
          toolName: toolName,
          success: false,
          error: 'Tool not found: $toolName',
          errorType: PluginExecutionErrorType.toolNotFound,
          timestamp: startedAt,
        ),
      );
    }

    final plugin = registry.pluginForTool(toolName);
    if (plugin == null) {
      return _fail(
        PluginExecutionResult(
          toolName: toolName,
          pluginId: null,
          success: false,
          error: 'Tool "$toolName" has no owning plugin',
          errorType: PluginExecutionErrorType.toolNotFound,
          timestamp: startedAt,
        ),
      );
    }

    // 2. Enabled check.
    if (!plugin.manifest.enabled) {
      return _fail(
        PluginExecutionResult(
          toolName: toolName,
          pluginId: plugin.id,
          success: false,
          error: 'Plugin "${plugin.id}" is disabled',
          errorType: PluginExecutionErrorType.pluginDisabled,
          timestamp: startedAt,
        ),
      );
    }

    // 3. Permission check.
    final missing = _missingPermissions(plugin.manifest, toolName);
    if (missing.isNotEmpty) {
      return _fail(
        PluginExecutionResult(
          toolName: toolName,
          pluginId: plugin.id,
          success: false,
          error: 'Permission denied: plugin "${plugin.id}" is missing '
              '${missing.map((p) => p.name).join(', ')} for tool "$toolName"',
          errorType: PluginExecutionErrorType.permissionDenied,
          timestamp: startedAt,
        ),
      );
    }

    // 4. Execution with timing and isolated error handling.
    final executionStart = DateTime.now();
    try {
      final data = await tool.execute(args);
      final duration = DateTime.now().difference(executionStart);
      final result = PluginExecutionResult(
        toolName: toolName,
        pluginId: plugin.id,
        success: true,
        data: data,
        duration: duration,
        timestamp: DateTime.now(),
      );
      _log(result);
      return result;
    } catch (e, stackTrace) {
      final duration = DateTime.now().difference(executionStart);
      final result = PluginExecutionResult(
        toolName: toolName,
        pluginId: plugin.id,
        success: false,
        error: e.toString(),
        errorType: PluginExecutionErrorType.executionFailed,
        duration: duration,
        timestamp: DateTime.now(),
      );
      _log(result);
      // The stack trace is intentionally dropped from the public result but
      // surfaced in debug builds through the log for diagnostics.
      assert(() {
        // ignore: avoid_print
        print('[PluginExecutor] Tool "$toolName" failed: $e\n$stackTrace');
        return true;
      }());
      return result;
    }
  }

  /// Permission-denying variant that throws [PermissionDeniedException].
  ///
  /// Useful for callers that treat denied tools as fatal (e.g. direct UI
  /// actions), while the Hermes pipeline uses the non-throwing [execute].
  Future<dynamic> executeOrThrow(
    String toolName,
    Map<String, dynamic> args,
  ) async {
    final result = await execute(toolName, args);
    if (!result.success) {
      throw PluginExecutionException(toolName, result.error ?? 'Unknown error');
    }
    return result.data;
  }

  List<PluginPermission> _missingPermissions(
    PluginManifest manifest,
    String toolName,
  ) {
    final required = permissionPolicy.requiredFor(toolName);
    if (required.isEmpty) return const [];
    final granted = manifest.permissions.toSet();
    return required.where((p) => !granted.contains(p)).toList();
  }

  PluginExecutionResult _fail(PluginExecutionResult result) {
    _log(result);
    return result;
  }

  void _log(PluginExecutionResult result) {
    _executionLogs.add(
      PluginExecutionLog(
        toolName: result.toolName,
        pluginId: result.pluginId ?? 'unknown',
        success: result.success,
        error: result.error,
        duration: result.duration,
        timestamp: result.timestamp,
        outputSummary: _summarize(result.data),
      ),
    );
  }

  String? _summarize(dynamic data) {
    if (data == null) return null;
    final raw = data.toString();
    if (raw.length <= 120) return raw;
    return '${raw.substring(0, 120)}…';
  }
}
