import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../../../core/domain/usecases/task_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';

final createTaskUseCaseProvider = Provider((ref) => CreateTaskUseCase(ref.watch(taskRepoProvider)));
final updateTaskUseCaseProvider = Provider((ref) => UpdateTaskUseCase(ref.watch(taskRepoProvider)));
final deleteTaskUseCaseProvider = Provider((ref) => DeleteTaskUseCase(ref.watch(taskRepoProvider)));

/// Grouping mode for the simple grouping feature.
enum TaskGroupBy { none, status, priority }

class TasksState {
  final List<TaskEntity> tasks;
  final String viewMode; // 'kanban' | 'list'
  final String searchQuery;
  final String selectedStatusFilter; // 'all' | 'todo' | 'in_progress' | 'completed'
  final String selectedPriorityFilter; // 'all' | 'urgent' | 'high' | 'medium' | 'low'
  final String sortBy; // 'due_date' | 'priority' | 'newest'
  final TaskGroupBy groupBy;
  final String? selectedTaskId;
  final bool isLoading;
  final String? error;

  const TasksState({
    this.tasks = const [],
    this.viewMode = 'kanban',
    this.searchQuery = '',
    this.selectedStatusFilter = 'all',
    this.selectedPriorityFilter = 'all',
    this.sortBy = 'newest',
    this.groupBy = TaskGroupBy.none,
    this.selectedTaskId,
    this.isLoading = false,
    this.error,
  });

  List<TaskEntity> get filteredTasks {
    final list = tasks.where((t) {
      final matchesSearch = t.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          t.description.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesStatus = selectedStatusFilter == 'all' || t.status.name == selectedStatusFilter;
      final matchesPriority = selectedPriorityFilter == 'all' || t.priority.name == selectedPriorityFilter;
      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();

    if (sortBy == 'priority') {
      list.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    } else if (sortBy == 'due_date') {
      list.sort((a, b) => (a.dueDate ?? '9999').compareTo(b.dueDate ?? '9999'));
    } else {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return list;
  }

  /// Returns tasks grouped by the current [groupBy] mode.
  /// Returns a map of group label → tasks.
  Map<String, List<TaskEntity>> get groupedTasks {
    final result = <String, List<TaskEntity>>{};
    final list = filteredTasks;

    switch (groupBy) {
      case TaskGroupBy.none:
        result['All Tasks'] = list;
        break;
      case TaskGroupBy.status:
        for (final status in TaskStatus.values) {
          final group = list.where((t) => t.status == status).toList();
          if (group.isNotEmpty) {
            result[_statusLabel(status)] = group;
          }
        }
        break;
      case TaskGroupBy.priority:
        for (final priority in TaskPriority.values) {
          final group = list.where((t) => t.priority == priority).toList();
          if (group.isNotEmpty) {
            result[_priorityLabel(priority)] = group;
          }
        }
        break;
    }
    return result;
  }

  TaskEntity? taskById(String? id) {
    if (id == null) return null;
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<TaskEntity> tasksByStatus(TaskStatus status) {
    return filteredTasks.where((t) => t.status == status).toList();
  }

  TasksState copyWith({
    List<TaskEntity>? tasks,
    String? viewMode,
    String? searchQuery,
    String? selectedStatusFilter,
    String? selectedPriorityFilter,
    String? sortBy,
    TaskGroupBy? groupBy,
    String? selectedTaskId,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      viewMode: viewMode ?? this.viewMode,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatusFilter: selectedStatusFilter ?? this.selectedStatusFilter,
      selectedPriorityFilter: selectedPriorityFilter ?? this.selectedPriorityFilter,
      sortBy: sortBy ?? this.sortBy,
      groupBy: groupBy ?? this.groupBy,
      selectedTaskId: selectedTaskId ?? this.selectedTaskId,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  static String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return '📋 To Do';
      case TaskStatus.inProgress:
        return '⏳ In Progress';
      case TaskStatus.completed:
        return '✅ Done';
    }
  }

  static String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return '🟢 Low';
      case TaskPriority.medium:
        return '🟡 Medium';
      case TaskPriority.high:
        return '🟠 High';
      case TaskPriority.urgent:
        return '🔴 Urgent';
    }
  }
}

class TasksNotifier extends StateNotifier<TasksState> {
  final Ref ref;

  TasksNotifier(this.ref) : super(const TasksState()) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final getUseCase = ref.read(getTasksUseCaseProvider);

    final res = await getUseCase.execute(spaceId: activeSpace?.id);

    if (res.isSuccess) {
      state = state.copyWith(tasks: res.valueOrNull ?? [], isLoading: false);
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  void setViewMode(String mode) {
    state = state.copyWith(viewMode: mode);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(String status) {
    state = state.copyWith(selectedStatusFilter: status);
  }

  void setPriorityFilter(String priority) {
    state = state.copyWith(selectedPriorityFilter: priority);
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
  }

  void setGroupBy(TaskGroupBy groupBy) {
    state = state.copyWith(groupBy: groupBy);
  }

  void selectTask(String? taskId) {
    state = state.copyWith(selectedTaskId: taskId);
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required TaskStatus status,
    String? dueDate,
    List<SubtaskItem> subtasks = const [],
  }) async {
    final activeSpace = ref.read(activeSpaceProvider);
    final createUseCase = ref.read(createTaskUseCaseProvider);

    final newTask = TaskEntity(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      title: title.isEmpty ? 'Untitled Task' : title,
      description: description,
      spaceId: activeSpace?.id,
      priority: priority,
      status: status,
      dueDate: dueDate,
      subtasks: subtasks,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final res = await createUseCase.execute(newTask);
    if (res.isSuccess) {
      await loadTasks();
      return true;
    }
    return false;
  }

  Future<bool> updateTask(TaskEntity task) async {
    final updateUseCase = ref.read(updateTaskUseCaseProvider);
    final res = await updateUseCase.execute(task);
    if (res.isSuccess) {
      await loadTasks();
      return true;
    }
    return false;
  }

  Future<bool> toggleTaskStatus(TaskEntity task) async {
    final newStatus = task.isCompleted ? TaskStatus.todo : TaskStatus.completed;
    final updated = TaskEntity(
      id: task.id,
      title: task.title,
      description: task.description,
      spaceId: task.spaceId,
      noteId: task.noteId,
      status: newStatus,
      priority: task.priority,
      dueDate: task.dueDate,
      subtasks: task.subtasks,
      labels: task.labels,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    return updateTask(updated);
  }

  Future<bool> setTaskStatus(TaskEntity task, TaskStatus newStatus) async {
    final updated = TaskEntity(
      id: task.id,
      title: task.title,
      description: task.description,
      spaceId: task.spaceId,
      noteId: task.noteId,
      status: newStatus,
      priority: task.priority,
      dueDate: task.dueDate,
      subtasks: task.subtasks,
      labels: task.labels,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    return updateTask(updated);
  }

  Future<bool> toggleSubtask(TaskEntity task, String subtaskId) async {
    final updatedSubtasks = task.subtasks.map((st) {
      if (st.id == subtaskId) {
        return SubtaskItem(id: st.id, title: st.title, completed: !st.completed);
      }
      return st;
    }).toList();

    final updated = TaskEntity(
      id: task.id,
      title: task.title,
      description: task.description,
      spaceId: task.spaceId,
      noteId: task.noteId,
      status: task.status,
      priority: task.priority,
      dueDate: task.dueDate,
      subtasks: updatedSubtasks,
      labels: task.labels,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    return updateTask(updated);
  }

  /// Adds a new subtask to [task] and persists via UpdateTaskUseCase.
  Future<bool> addSubtask(TaskEntity task, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return false;

    final newSubtask = SubtaskItem(
      id: 'st_${DateTime.now().millisecondsSinceEpoch}',
      title: trimmed,
      completed: false,
    );
    final updated = TaskEntity(
      id: task.id,
      title: task.title,
      description: task.description,
      spaceId: task.spaceId,
      noteId: task.noteId,
      status: task.status,
      priority: task.priority,
      dueDate: task.dueDate,
      subtasks: [...task.subtasks, newSubtask],
      labels: task.labels,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    return updateTask(updated);
  }

  /// Removes a subtask from [task] and persists via UpdateTaskUseCase.
  Future<bool> removeSubtask(TaskEntity task, String subtaskId) async {
    final updatedSubtasks =
        task.subtasks.where((st) => st.id != subtaskId).toList();

    final updated = TaskEntity(
      id: task.id,
      title: task.title,
      description: task.description,
      spaceId: task.spaceId,
      noteId: task.noteId,
      status: task.status,
      priority: task.priority,
      dueDate: task.dueDate,
      subtasks: updatedSubtasks,
      labels: task.labels,
      createdAt: task.createdAt,
      updatedAt: DateTime.now(),
    );
    return updateTask(updated);
  }

  Future<bool> deleteTask(String taskId) async {
    final deleteUseCase = ref.read(deleteTaskUseCaseProvider);
    final res = await deleteUseCase.execute(taskId);
    if (res.isSuccess) {
      if (state.selectedTaskId == taskId) {
        state = state.copyWith(selectedTaskId: null);
      }
      await loadTasks();
      return true;
    }
    return false;
  }
}

final tasksNotifierProvider = StateNotifierProvider<TasksNotifier, TasksState>((ref) {
  return TasksNotifier(ref);
});
