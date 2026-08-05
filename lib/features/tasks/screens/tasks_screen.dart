import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/tasks_providers.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  void _openCreateOrEditTaskDialog(BuildContext context, WidgetRef ref, [TaskEntity? taskToEdit]) {
    final titleController = TextEditingController(text: taskToEdit?.title ?? '');
    final descController = TextEditingController(text: taskToEdit?.description ?? '');
    final dueDateController = TextEditingController(text: taskToEdit?.dueDate ?? 'Today');
    final subtaskController = TextEditingController();
    TaskPriority selectedPriority = taskToEdit?.priority ?? TaskPriority.high;
    TaskStatus selectedStatus = taskToEdit?.status ?? TaskStatus.todo;
    List<SubtaskItem> subtasks = List.from(taskToEdit?.subtasks ?? []);

    VyseraGenericModal.show(
      context,
      title: taskToEdit == null ? '✨ Create New Task' : '✏️ Edit Task: ${taskToEdit.title}',
      child: StatefulBuilder(
        builder: (ctx, setStateModal) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VyseraTextField(
                label: 'Task Title',
                placeholder: 'e.g. Implement Riverpod Provider...',
                controller: titleController,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Description',
                placeholder: 'Task details or acceptance criteria...',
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
                          .map((s) => DropdownMenuItem(value: s, child: Text(s.name.toUpperCase())))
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
                placeholder: 'Today, Tomorrow, or YYYY-MM-DD',
                controller: dueDateController,
              ),
              const SizedBox(height: 16.0),
              Text('Subtasks Checklist (${subtasks.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8.0),
              ...subtasks.map((st) {
                return Row(
                  children: [
                    VyseraCheckbox(
                      label: st.title,
                      value: st.completed,
                      onChanged: (val) {
                        setStateModal(() {
                          final idx = subtasks.indexWhere((s) => s.id == st.id);
                          if (idx != -1) {
                            subtasks[idx] = SubtaskItem(id: st.id, title: st.title, completed: val ?? false);
                          }
                        });
                      },
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16.0),
                      onPressed: () {
                        setStateModal(() => subtasks.removeWhere((s) => s.id == st.id));
                      },
                    ),
                  ],
                );
              }),
              Row(
                children: [
                  Expanded(
                    child: VyseraTextField(
                      label: '',
                      placeholder: 'Add new subtask title...',
                      controller: subtaskController,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  VyseraButton(
                    label: 'Add',
                    size: VyseraButtonSize.sm,
                    onPressed: () {
                      final text = subtaskController.text.trim();
                      if (text.isNotEmpty) {
                        setStateModal(() {
                          subtasks.add(SubtaskItem(
                            id: 'st_${DateTime.now().millisecondsSinceEpoch}',
                            title: text,
                            completed: false,
                          ));
                          subtaskController.clear();
                        });
                      }
                    },
                  ),
                ],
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
          label: taskToEdit == null ? 'Create Task' : 'Save Changes',
          onPressed: () async {
            final title = titleController.text.trim();
            if (title.isEmpty) {
              VyseraToastService.show(context, message: 'Task title is required', type: VyseraToastType.warning);
              return;
            }

            Navigator.of(context).pop();
            final notifier = ref.read(tasksNotifierProvider.notifier);

            if (taskToEdit == null) {
              final ok = await notifier.createTask(
                title: title,
                description: descController.text.trim(),
                priority: selectedPriority,
                status: selectedStatus,
                dueDate: dueDateController.text.trim(),
                subtasks: subtasks,
              );
              if (context.mounted && ok) {
                VyseraToastService.show(context, message: 'Task "$title" created!', type: VyseraToastType.success);
              }
            } else {
              final updated = TaskEntity(
                id: taskToEdit.id,
                title: title,
                description: descController.text.trim(),
                spaceId: taskToEdit.spaceId,
                noteId: taskToEdit.noteId,
                status: selectedStatus,
                priority: selectedPriority,
                dueDate: dueDateController.text.trim(),
                subtasks: subtasks,
                labels: taskToEdit.labels,
                createdAt: taskToEdit.createdAt,
                updatedAt: DateTime.now(),
              );
              final ok = await notifier.updateTask(updated);
              if (context.mounted && ok) {
                VyseraToastService.show(context, message: 'Task updated!', type: VyseraToastType.success);
              }
            }
          },
        ),
      ],
    );
  }

  Widget _buildTaskCard(BuildContext context, WidgetRef ref, TaskEntity task) {
    final notifier = ref.read(tasksNotifierProvider.notifier);
    final completedCount = task.subtasks.where((s) => s.completed).length;
    final totalSubtasks = task.subtasks.length;
    final progress = totalSubtasks == 0 ? 0.0 : completedCount / totalSubtasks;

    VyseraBadgeVariant priorityVariant;
    switch (task.priority) {
      case TaskPriority.urgent:
        priorityVariant = VyseraBadgeVariant.danger;
        break;
      case TaskPriority.high:
        priorityVariant = VyseraBadgeVariant.warning;
        break;
      case TaskPriority.medium:
        priorityVariant = VyseraBadgeVariant.primary;
        break;
      case TaskPriority.low:
        priorityVariant = VyseraBadgeVariant.neutral;
        break;
    }

    return VyseraCard(
      isBento: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VyseraCheckbox(
                label: '',
                value: task.isCompleted,
                onChanged: (_) async {
                  await notifier.toggleTaskStatus(task);
                  if (context.mounted) {
                    VyseraToastService.show(
                      context,
                      message: task.isCompleted ? 'Task marked active' : 'Task completed! 🎉',
                      type: VyseraToastType.success,
                    );
                  }
                },
              ),
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.0,
                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              VyseraBadge(label: task.priority.name.toUpperCase(), variant: priorityVariant),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 6.0),
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
          const SizedBox(height: 12.0),

          // Subtasks progress bar & interactive checklist
          if (totalSubtasks > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtasks ($completedCount/$totalSubtasks)', style: const TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold)),
                Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 12.0)),
              ],
            ),
            const SizedBox(height: 4.0),
            VyseraProgressBar(value: progress),
            const SizedBox(height: 8.0),
            ...task.subtasks.map((st) {
              return VyseraCheckbox(
                label: st.title,
                value: st.completed,
                onChanged: (_) => notifier.toggleSubtask(task, st.id),
              );
            }),
            const SizedBox(height: 8.0),
          ],

          // Footer meta info & action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (task.dueDate != null)
                    VyseraBadge(label: '📅 ${task.dueDate}', variant: VyseraBadgeVariant.neutral),
                  if (task.noteId != null) ...[
                    const SizedBox(width: 6.0),
                    const VyseraBadge(label: '📝 Linked Note', variant: VyseraBadgeVariant.primary),
                  ],
                ],
              ),
              Row(
                children: [
                  VyseraIconButton(
                    icon: Icons.edit_outlined,
                    size: 18.0,
                    onPressed: () => _openCreateOrEditTaskDialog(context, ref, task),
                  ),
                  VyseraIconButton(
                    icon: Icons.delete_outline,
                    size: 18.0,
                    onPressed: () {
                      VyseraDeleteDialog.show(
                        context,
                        itemName: task.title,
                        onDelete: () async {
                          await notifier.deleteTask(task.id);
                          if (context.mounted) {
                            VyseraToastService.show(context, message: 'Task deleted', type: VyseraToastType.info);
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tasksNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final isDesktopOrTablet = !Breakpoints.isMobile(context);

    // Active Space Reactive Cascade
    ref.listen(activeSpaceProvider, (prev, next) {
      ref.read(tasksNotifierProvider.notifier).loadTasks();
    });

    if (state.isLoading) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 250.0),
      );
    }

    if (state.error != null) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => ref.read(tasksNotifierProvider.notifier).loadTasks(),
        ),
      );
    }

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER BAR ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('⚡ Tasks & Action Items', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 4.0),
                    Text(
                      activeSpace != null
                          ? 'Filtered by Space: ${activeSpace.icon} ${activeSpace.name}'
                          : 'All Workspace Tasks',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    VyseraButton(
                      label: state.viewMode == 'kanban' ? 'List View' : 'Kanban Board',
                      icon: state.viewMode == 'kanban' ? Icons.format_list_bulleted : Icons.view_kanban,
                      variant: VyseraButtonVariant.outline,
                      onPressed: () {
                        ref.read(tasksNotifierProvider.notifier).setViewMode(
                              state.viewMode == 'kanban' ? 'list' : 'kanban',
                            );
                      },
                    ),
                    const SizedBox(width: 8.0),
                    VyseraButton(
                      label: 'New Task',
                      icon: Icons.add,
                      onPressed: () => _openCreateOrEditTaskDialog(context, ref),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // --- FILTERS & SEARCH ROW ---
            Row(
              children: [
                Expanded(
                  child: VyseraSearchField(
                    placeholder: 'Search tasks by title or description...',
                    onChanged: (val) => ref.read(tasksNotifierProvider.notifier).setSearchQuery(val),
                  ),
                ),
                const SizedBox(width: 12.0),
                Wrap(
                  spacing: 6.0,
                  children: [
                    VyseraChip(
                      label: 'All Status',
                      isSelected: state.selectedStatusFilter == 'all',
                      onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('all'),
                    ),
                    VyseraChip(
                      label: '📋 Todo',
                      isSelected: state.selectedStatusFilter == 'todo',
                      onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('todo'),
                    ),
                    VyseraChip(
                      label: '⏳ In Progress',
                      isSelected: state.selectedStatusFilter == 'in_progress',
                      onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('in_progress'),
                    ),
                    VyseraChip(
                      label: '✅ Done',
                      isSelected: state.selectedStatusFilter == 'completed',
                      onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('completed'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // --- MAIN VIEW: KANBAN BOARD OR LIST VIEW ---
            if (state.filteredTasks.isEmpty)
              VyseraEmptyState(
                icon: Icons.task_alt_outlined,
                title: 'No Tasks Found',
                description: 'No action items match filter in "${activeSpace?.name ?? 'All Spaces'}".',
                ctaLabel: 'Create New Task',
                onCtaPressed: () => _openCreateOrEditTaskDialog(context, ref),
              )
            else if (state.viewMode == 'kanban' && isDesktopOrTablet)
              // KANBAN 3 COLUMNS BOARD
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Column 1: Todo
                  Expanded(
                    child: VyseraSectionCard(
                      title: '📋 Todo',
                      subtitle: '${state.tasksByStatus(TaskStatus.todo).length} Items',
                      child: Column(
                        children: state
                            .tasksByStatus(TaskStatus.todo)
                            .map((task) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: _buildTaskCard(context, ref, task),
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  // Column 2: In Progress
                  Expanded(
                    child: VyseraSectionCard(
                      title: '⏳ In Progress',
                      subtitle: '${state.tasksByStatus(TaskStatus.inProgress).length} Items',
                      child: Column(
                        children: state
                            .tasksByStatus(TaskStatus.inProgress)
                            .map((task) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: _buildTaskCard(context, ref, task),
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  // Column 3: Completed
                  Expanded(
                    child: VyseraSectionCard(
                      title: '✅ Completed',
                      subtitle: '${state.tasksByStatus(TaskStatus.completed).length} Items',
                      child: Column(
                        children: state
                            .tasksByStatus(TaskStatus.completed)
                            .map((task) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: _buildTaskCard(context, ref, task),
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                ],
              )
            else
              // LIST VIEW
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.filteredTasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                itemBuilder: (context, index) {
                  return _buildTaskCard(context, ref, state.filteredTasks[index]);
                },
              ),
          ],
        ),
      ),
    );
  }
}
