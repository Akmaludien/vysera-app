import '../../domain/repositories/task_repository.dart';
import '../../domain/entities/task_entity.dart';
import 'hermes_tool_interface.dart';

class CreateTaskTool implements HermesTool {
  final TaskRepository taskRepo;

  CreateTaskTool(this.taskRepo);

  @override
  String get name => 'CreateTaskTool';

  @override
  String get description => 'Creates a new task item in the active workspace.';

  @override
  Map<String, dynamic> get parameters => {
        'title': 'String (Task title)',
        'description': 'String? (Optional details)',
        'priority': 'String? (low | medium | high | urgent)',
      };

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    final title = args['title'] as String? ?? 'New Task';
    final description = args['description'] as String? ?? '';
    final priorityStr = args['priority'] as String? ?? 'medium';

    final priority = TaskPriority.values.firstWhere(
      (e) => e.name == priorityStr,
      orElse: () => TaskPriority.medium,
    );

    final newTask = TaskEntity(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      priority: priority,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final created = await taskRepo.createTask(newTask);
    return {'status': 'success', 'taskId': created.id, 'title': created.title};
  }
}
