import '../../../shared/result.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetTasksUseCase {
  final TaskRepository repository;
  GetTasksUseCase(this.repository);

  Future<Result<List<TaskEntity>, Exception>> execute({String? spaceId}) async {
    try {
      final tasks = await repository.getTasks(spaceId: spaceId);
      return Result.success(tasks);
    } catch (e) {
      return Result.failure(Exception('Failed to get tasks: $e'));
    }
  }
}

class CreateTaskUseCase {
  final TaskRepository repository;
  CreateTaskUseCase(this.repository);

  Future<Result<TaskEntity, Exception>> execute(TaskEntity task) async {
    try {
      final created = await repository.createTask(task);
      return Result.success(created);
    } catch (e) {
      return Result.failure(Exception('Failed to create task: $e'));
    }
  }
}

class UpdateTaskUseCase {
  final TaskRepository repository;
  UpdateTaskUseCase(this.repository);

  Future<Result<TaskEntity, Exception>> execute(TaskEntity task) async {
    try {
      final updated = await repository.updateTask(task);
      return Result.success(updated);
    } catch (e) {
      return Result.failure(Exception('Failed to update task: $e'));
    }
  }
}

class DeleteTaskUseCase {
  final TaskRepository repository;
  DeleteTaskUseCase(this.repository);

  Future<Result<void, Exception>> execute(String taskId) async {
    try {
      await repository.deleteTask(taskId);
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to delete task: $e'));
    }
  }
}
