import 'package:isar/isar.dart';
import '../../../../domain/entities/task_entity.dart';
import '../../../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';
import '../fast_hash.dart';

class IsarTaskRepository implements TaskRepository {
  final Isar isar;

  IsarTaskRepository(this.isar);

  @override
  Future<List<TaskEntity>> getTasks({String? spaceId}) async {
    final models = await isar.taskModels.where().findAll();
    if (models.isEmpty) {
      final defaultTask = TaskEntity(
        id: 'task_1',
        title: 'Finalize Flutter Today Dashboard Bento Grid',
        description: 'Implement real Riverpod state management and cards.',
        spaceId: 'spc_q4_strategy',
        priority: TaskPriority.urgent,
        status: TaskStatus.inProgress,
        dueDate: 'Today',
        subtasks: const [
          SubtaskItem(id: 'st1', title: 'Setup Bento Grid Layout', completed: true),
          SubtaskItem(id: 'st2', title: 'Wire Riverpod Data Feeds', completed: false),
        ],
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now(),
      );
      await createTask(defaultTask);
      return [defaultTask];
    }
    final tasks = models.map((m) => m.toEntity()).toList();
    if (spaceId == null) return tasks;
    return tasks.where((t) => t.spaceId == spaceId).toList();
  }

  @override
  Future<TaskEntity?> getTaskById(String id) async {
    final model = await isar.taskModels.get(fastHash(id));
    return model?.toEntity();
  }

  @override
  Future<TaskEntity> createTask(TaskEntity task) async {
    final model = TaskModel.fromEntity(task);
    await isar.writeTxn(() async {
      await isar.taskModels.put(model);
    });
    return task;
  }

  @override
  Future<TaskEntity> updateTask(TaskEntity task) async {
    final model = TaskModel.fromEntity(task);
    await isar.writeTxn(() async {
      await isar.taskModels.put(model);
    });
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    await isar.writeTxn(() async {
      await isar.taskModels.delete(fastHash(id));
    });
  }
}
