import '../../../domain/repositories/search_repository.dart';
import '../../tools/hermes_tool_interface.dart';
import '../../tools/search_workspace_tool.dart';
import '../hermes_plugin.dart';
import '../models/plugin_manifest.dart';
import '../models/plugin_permission.dart';

/// Builtin Search plugin.
///
/// Exposes [SearchWorkspaceTool] which searches tasks, notes, files, spaces
/// and calendar events matching a query string.
class SearchPlugin extends HermesPlugin {
  final SearchRepository searchRepo;

  SearchPlugin({required this.searchRepo});

  @override
  PluginManifest get manifest => const PluginManifest(
        id: 'search',
        name: 'Search',
        description: 'Searches tasks, notes, files, spaces, and calendar events across the workspace.',
        version: '1.0.0',
        author: 'Vysera',
        permissions: [PluginPermission.workspaceRead],
        toolNames: ['SearchWorkspaceTool'],
      );

  @override
  List<HermesTool> get tools => [SearchWorkspaceTool(searchRepo)];
}
