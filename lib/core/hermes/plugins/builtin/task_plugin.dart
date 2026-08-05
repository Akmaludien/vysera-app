import '../../../domain/repositories/task_repository.dart';
import '../../tools/hermes_tool_interface.dart';
import '../../tools/create_task_tool.dart';
import '../hermes_plugin.dart';
import '../models/plugin_manifest.dart';
import '../models/plugin_permission.dart';

/// Builtin Task plugin.
///
/// Exposes [CreateTaskTool] which creates a new task item in the active
/// workspace.
class TaskPlugin extends HermesPlugin {
  final TaskRepository taskRepo;

  TaskPlugin({required this.taskRepo});

  @override
  PluginManifest get manifest => const PluginManifest(
        id: 'task',
        name: 'Task',
        description: 'Creates and manages task items in the workspace.',
        version: '1.0.0',
        author: 'Vysera',
        permissions: [PluginPermission.taskRead, PluginPermission.taskWrite],
        toolNames: ['CreateTaskTool'],
      );

  @override
  List<HermesTool> get tools => [CreateTaskTool(taskRepo)];
}
