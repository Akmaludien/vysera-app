import 'package:isar/isar.dart';
import '../../../../domain/entities/task_entity.dart';
import '../fast_hash.dart';

part 'task_model.g.dart';

@embedded
class SubtaskItemModel {
  String? id;
  String? title;
  bool? completed;

  SubtaskItemModel({
    this.id,
    this.title,
    this.completed,
  });

  factory SubtaskItemModel.fromEntity(SubtaskItem entity) {
    return SubtaskItemModel(
      id: entity.id,
      title: entity.title,
      completed: entity.completed,
    );
  }

  SubtaskItem toEntity() {
    return SubtaskItem(
      id: id ?? '',
      title: title ?? '',
      completed: completed ?? false,
    );
  }
}

@collection
class TaskModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String title;
  final String description;
  final String? spaceId;
  final String? noteId;

  @enumerated
  final TaskStatus status;

  @enumerated
  final TaskPriority priority;

  final String? dueDate;
  final List<SubtaskItemModel> subtasks;
  final List<String> labels;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.spaceId,
    this.noteId,
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.subtasks = const [],
    this.labels = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      spaceId: entity.spaceId,
      noteId: entity.noteId,
      status: entity.status,
      priority: entity.priority,
      dueDate: entity.dueDate,
      subtasks: entity.subtasks.map((st) => SubtaskItemModel.fromEntity(st)).toList(),
      labels: entity.labels,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      spaceId: spaceId,
      noteId: noteId,
      status: status,
      priority: priority,
      dueDate: dueDate,
      subtasks: subtasks.map((st) => st.toEntity()).toList(),
      labels: labels,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
