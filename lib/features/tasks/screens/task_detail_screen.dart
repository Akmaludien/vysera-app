import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../providers/tasks_providers.dart';

/// Task Detail Screen — full task view with subtask checklist, edit/delete,
/// status/priority changes, and add/remove subtask support.
class TaskDetailScreen extends ConsumerWidget {
  final String? taskId;

  const TaskDetailScreen({
    super.key,
    this.taskId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tasksNotifierProvider);
    final task = state.taskById(taskId) ?? state.taskById(state.selectedTaskId);
    final notifier = ref.read(tasksNotifierProvider.notifier);

    if (task == null) {
      return SingleChildScrollView(
        child: AdaptivePadding(
          child: VyseraEmptyState(
            icon: Icons.task_alt_outlined,
            title: 'Task Not Found',
            description: 'The task you are looking for does not exist.',
            ctaLabel: 'Back to Tasks',
            onCtaPressed: () => context.go('/tasks'),
          ),
        ),
      );
    }

    final completedCount = task.subtasks.where((s) => s.completed).length;
    final totalSubtasks = task.subtasks.length;
    final progress = totalSubtasks == 0 ? 0.0 : completedCount / totalSubtasks;

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Back bar ──
            Row(
              children: [
                VyseraIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back to Tasks List',
                  onPressed: () => context.go('/tasks'),
                ),
                const SizedBox(width: 8.0),
                Text('Task Detail', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                VyseraButton(
                  label: 'Edit',
                  icon: Icons.edit,
                  size: VyseraButtonSize.sm,
                  variant: VyseraButtonVariant.outline,
                  onPressed: () => _openEditTaskDialog(context, ref, task),
                ),
                const SizedBox(width: 8.0),
                VyseraButton(
                  label: 'Delete',
                  icon: Icons.delete_outline,
                  size: VyseraButtonSize.sm,
                  variant: VyseraButtonVariant.danger,
                  onPressed: () {
                    VyseraDeleteDialog.show(
                      context,
                      itemName: task.title,
                      onDelete: () async {
                        await notifier.deleteTask(task.id);
                        if (context.mounted) {
                          VyseraToastService.show(context, message: 'Task deleted', type: VyseraToastType.info);
                          context.go('/tasks');
                        }
                      },
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // ── Main detail card ──
            VyseraSectionCard(
              title: task.title,
              subtitle: 'Created: ${task.createdAt.toIso8601String().substring(0, 10)} · Updated: ${task.updatedAt.toIso8601String().substring(0, 16)}',
              trailing: Wrap(
                spacing: 6.0,
                children: [
                  VyseraBadge(label: task.priority.name.toUpperCase(), variant: _priorityVariant(task.priority)),
                  VyseraBadge(label: _statusLabel(task.status), variant: _statusVariant(task.status)),
                  if (task.dueDate != null && task.dueDate!.isNotEmpty)
                    VyseraBadge(label: '📅 ${task.dueDate}', variant: VyseraBadgeVariant.neutral),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Text(
                    task.description.isEmpty ? 'No description provided.' : task.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20.0),

                  // Status + Priority quick controls
                  Row(
                    children: [
                      Expanded(
                        child: VyseraDropdown<TaskStatus>(
                          label: 'Status',
                          value: task.status,
                          items: TaskStatus.values
                              .map((s) => DropdownMenuItem(value: s, child: Text(_statusLabel(s))))
                              .toList(),
                          onChanged: (val) async {
                            if (val != null && val != task.status) {
                              final ok = await notifier.setTaskStatus(task, val);
                              if (context.mounted && ok) {
                                VyseraToastService.show(context, message: 'Status updated to ${_statusLabel(val)}', type: VyseraToastType.success);
                              }
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: VyseraDropdown<TaskPriority>(
                          label: 'Priority',
                          value: task.priority,
                          items: TaskPriority.values
                              .map((p) => DropdownMenuItem(value: p, child: Text(p.name.toUpperCase())))
                              .toList(),
                          onChanged: (val) async {
                            if (val != null && val != task.priority) {
                              final updated = TaskEntity(
                                id: task.id,
                                title: task.title,
                                description: task.description,
                                spaceId: task.spaceId,
                                noteId: task.noteId,
                                status: task.status,
                                priority: val,
                                dueDate: task.dueDate,
                                subtasks: task.subtasks,
                                labels: task.labels,
                                createdAt: task.createdAt,
                                updatedAt: DateTime.now(),
                              );
                              final ok = await notifier.updateTask(updated);
                              if (context.mounted && ok) {
                                VyseraToastService.show(context, message: 'Priority updated', type: VyseraToastType.success);
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),

                  // Subtask checklist
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtasks ($completedCount/$totalSubtasks)', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 13.0)),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  VyseraProgressBar(value: progress),
                  const SizedBox(height: 12.0),

                  if (totalSubtasks == 0)
                    Text('No subtasks yet. Add one below.', style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ))
                  else
                    ...task.subtasks.map((st) {
                      return Row(
                        children: [
                          Expanded(
                            child: VyseraCheckbox(
                              label: st.title,
                              value: st.completed,
                              onChanged: (_) => notifier.toggleSubtask(task, st.id),
                            ),
                          ),
                          VyseraIconButton(
                            icon: Icons.close,
                            size: 16.0,
                            tooltip: 'Remove Subtask',
                            onPressed: () async {
                              final ok = await notifier.removeSubtask(task, st.id);
                              if (context.mounted && ok) {
                                VyseraToastService.show(context, message: 'Subtask removed', type: VyseraToastType.info);
                              }
                            },
                          ),
                        ],
                      );
                    }),
                  const SizedBox(height: 8.0),

                  // Add subtask input
                  _AddSubtaskRow(task: task),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditTaskDialog(BuildContext context, WidgetRef ref, TaskEntity taskToEdit) {
    final titleController = TextEditingController(text: taskToEdit.title);
    final descController = TextEditingController(text: taskToEdit.description);
    final dueDateController = TextEditingController(text: taskToEdit.dueDate ?? '');
    TaskPriority selectedPriority = taskToEdit.priority;
    TaskStatus selectedStatus = taskToEdit.status;

    VyseraGenericModal.show(
      context,
      title: '✏️ Edit Task: ${taskToEdit.title}',
      child: StatefulBuilder(
        builder: (ctx, setStateModal) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VyseraTextField(
                label: 'Task Title',
                controller: titleController,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Description',
                controller: descController,
                maxLines: 2,
              ),
              const SizedBox(height: 12.0),
              Row(
                children: [
                  Expanded(
                    child: VyseraDropdown<TaskPriority>(
                      label: 'Priority',
                      value: selectedPriority,
                      items: TaskPriority.values
                          .map((p) => DropdownMenuItem(value: p, child: Text(p.name.toUpperCase())))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setStateModal(() => selectedPriority = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: VyseraDropdown<TaskStatus>(
                      label: 'Status',
                      value: selectedStatus,
                      items: TaskStatus.values
                          .map((s) => DropdownMenuItem(value: s, child: Text(_statusLabel(s))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setStateModal(() => selectedStatus = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Due Date',
                placeholder: 'YYYY-MM-DD or Today / Tomorrow',
                controller: dueDateController,
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        VyseraButton(
          label: 'Save Changes',
          onPressed: () async {
            final title = titleController.text.trim();
            if (title.isEmpty) {
              VyseraToastService.show(context, message: 'Task title is required', type: VyseraToastType.warning);
              return;
            }
            Navigator.of(context).pop();
            final updated = TaskEntity(
              id: taskToEdit.id,
              title: title,
              description: descController.text.trim(),
              spaceId: taskToEdit.spaceId,
              noteId: taskToEdit.noteId,
              status: selectedStatus,
              priority: selectedPriority,
              dueDate: dueDateController.text.trim().isEmpty ? null : dueDateController.text.trim(),
              subtasks: taskToEdit.subtasks,
              labels: taskToEdit.labels,
              createdAt: taskToEdit.createdAt,
              updatedAt: DateTime.now(),
            );
            final ok = await ref.read(tasksNotifierProvider.notifier).updateTask(updated);
            if (context.mounted && ok) {
              VyseraToastService.show(context, message: 'Task updated!', type: VyseraToastType.success);
            }
          },
        ),
      ],
    );
  }

  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return '📋 To Do';
      case TaskStatus.inProgress:
        return '⏳ In Progress';
      case TaskStatus.completed:
        return '✅ Done';
    }
  }

  VyseraBadgeVariant _priorityVariant(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.urgent:
        return VyseraBadgeVariant.danger;
      case TaskPriority.high:
        return VyseraBadgeVariant.warning;
      case TaskPriority.medium:
        return VyseraBadgeVariant.primary;
      case TaskPriority.low:
        return VyseraBadgeVariant.neutral;
    }
  }

  VyseraBadgeVariant _statusVariant(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return VyseraBadgeVariant.neutral;
      case TaskStatus.inProgress:
        return VyseraBadgeVariant.warning;
      case TaskStatus.completed:
        return VyseraBadgeVariant.success;
    }
  }
}

/// Inline add-subtask row with a local controller.
class _AddSubtaskRow extends ConsumerStatefulWidget {
  final TaskEntity task;

  const _AddSubtaskRow({required this.task});

  @override
  ConsumerState<_AddSubtaskRow> createState() => _AddSubtaskRowState();
}

class _AddSubtaskRowState extends ConsumerState<_AddSubtaskRow> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: VyseraTextField(
            label: '',
            placeholder: 'Add a new subtask...',
            controller: _controller,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 8.0),
        VyseraButton(
          label: 'Add',
          size: VyseraButtonSize.sm,
          onPressed: () async {
            final text = _controller.text.trim();
            if (text.isEmpty) return;
            final ok = await ref
                .read(tasksNotifierProvider.notifier)
                .addSubtask(widget.task, text);
            if (context.mounted && ok) {
              VyseraToastService.show(context, message: 'Subtask added', type: VyseraToastType.success);
              _controller.clear();
            }
          },
        ),
      ],
    );
  }
}
