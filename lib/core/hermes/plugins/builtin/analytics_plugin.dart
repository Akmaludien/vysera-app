import '../../../domain/repositories/profile_repository.dart';
import '../../tools/hermes_tool_interface.dart';
import '../../tools/analyze_workspace_tool.dart';
import '../hermes_plugin.dart';
import '../models/plugin_manifest.dart';
import '../models/plugin_permission.dart';

/// Builtin Analytics plugin.
///
/// Exposes [AnalyzeWorkspaceTool] which calculates health metrics, activity
/// scores, and total item statistics for the workspace.
class AnalyticsPlugin extends HermesPlugin {
  final ProfileRepository profileRepo;

  AnalyticsPlugin({required this.profileRepo});

  @override
  PluginManifest get manifest => const PluginManifest(
        id: 'analytics',
        name: 'Analytics',
        description: 'Calculates workspace health metrics, activity scores, and item statistics.',
        version: '1.0.0',
        author: 'Vysera',
        permissions: [PluginPermission.workspaceRead],
        toolNames: ['AnalyzeWorkspaceTool'],
      );

  @override
  List<HermesTool> get tools => [AnalyzeWorkspaceTool(profileRepo)];
}
