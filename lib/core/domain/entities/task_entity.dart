import 'base_entity.dart';

enum TaskStatus { todo, inProgress, completed }
enum TaskPriority { low, medium, high, urgent }

class SubtaskItem {
  final String id;
  final String title;
  final bool completed;

  const SubtaskItem({required this.id, required this.title, this.completed = false});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'completed': completed};

  factory SubtaskItem.fromJson(Map<String, dynamic> json) => SubtaskItem(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    completed: json['completed'] as bool? ?? false,
  );
}

class TaskEntity extends BaseEntity {
  final String title;
  final String description;
  final String? spaceId;
  final String? noteId;
  final TaskStatus status;
  final TaskPriority priority;
  final String? dueDate;
  final List<SubtaskItem> subtasks;
  final List<String> labels;

  const TaskEntity({
    required super.id,
    required this.title,
    this.description = '',
    this.spaceId,
    this.noteId,
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.subtasks = const [],
    this.labels = const [],
    required super.createdAt,
    required super.updatedAt,
  });

  bool get isCompleted => status == TaskStatus.completed;

  int get completedSubtasksCount => subtasks.where((s) => s.completed).length;

  String? get subtaskProgressLabel => subtasks.isEmpty ? null : '$completedSubtasksCount/${subtasks.length}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'spaceId': spaceId,
    'noteId': noteId,
    'status': status.name,
    'priority': priority.name,
    'dueDate': dueDate,
    'subtasks': subtasks.map((s) => s.toJson()).toList(),
    'labels': labels,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory TaskEntity.fromJson(Map<String, dynamic> json) => TaskEntity(
    id: json['id'] as String,
    title: json['title'] as String? ?? 'Untitled Task',
    description: json['description'] as String? ?? '',
    spaceId: json['spaceId'] as String?,
    noteId: json['noteId'] as String?,
    status: TaskStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => TaskStatus.todo,
    ),
    priority: TaskPriority.values.firstWhere(
      (e) => e.name == json['priority'],
      orElse: () => TaskPriority.medium,
    ),
    dueDate: json['dueDate'] as String?,
    subtasks: (json['subtasks'] as List<dynamic>?)
        ?.map((s) => SubtaskItem.fromJson(s as Map<String, dynamic>))
        .toList() ?? [],
    labels: (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
    createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
    updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
  );
}
