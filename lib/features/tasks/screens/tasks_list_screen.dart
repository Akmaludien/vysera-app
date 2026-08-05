import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/tasks_providers.dart';

/// Tasks List Screen — full CRUD, filters, search, grouping, responsive.
class TasksListScreen extends ConsumerWidget {
  const TasksListScreen({super.key});

  void _openCreateOrEditTaskDialog(BuildContext context, WidgetRef ref, [TaskEntity? taskToEdit]) {
    final titleController = TextEditingController(text: taskToEdit?.title ?? '');
    final descController = TextEditingController(text: taskToEdit?.description ?? '');
    final dueDateController = TextEditingController(text: taskToEdit?.dueDate ?? '');
    final subtaskController = TextEditingController();
    TaskPriority selectedPriority = taskToEdit?.priority ?? TaskPriority.medium;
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
              const SizedBox(height: 16.0),
              Text('Subtasks Checklist (${subtasks.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8.0),
              ...subtasks.map((st) {
                return Row(
                  children: [
                    Expanded(
                      child: VyseraCheckbox(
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
                    ),
                    VyseraIconButton(
                      icon: Icons.close,
                      size: 16.0,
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
                dueDate: dueDateController.text.trim().isEmpty
                    ? null
                    : dueDateController.text.trim(),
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
                dueDate: dueDateController.text.trim().isEmpty ? null : dueDateController.text.trim(),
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

  Widget _buildTaskCard(BuildContext context, WidgetRef ref, TaskEntity task) {
    final notifier = ref.read(tasksNotifierProvider.notifier);
    final completedCount = task.subtasks.where((s) => s.completed).length;
    final totalSubtasks = task.subtasks.length;
    final progress = totalSubtasks == 0 ? 0.0 : completedCount / totalSubtasks;

    return VyseraCard(
      isBento: false,
      onTap: () {
        notifier.selectTask(task.id);
        if (Breakpoints.isMobile(context)) {
          context.go('/task-detail?id=${task.id}');
        }
      },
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
              VyseraBadge(label: task.priority.name.toUpperCase(), variant: _priorityVariant(task.priority)),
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
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 6.0,
            runSpacing: 4.0,
            children: [
              VyseraBadge(label: _statusLabel(task.status), variant: _statusVariant(task.status)),
              if (task.dueDate != null && task.dueDate!.isNotEmpty)
                VyseraBadge(label: '📅 ${task.dueDate}', variant: VyseraBadgeVariant.neutral),
            ],
          ),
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
            ...task.subtasks.take(3).map((st) {
              return VyseraCheckbox(
                label: st.title,
                value: st.completed,
                onChanged: (_) => notifier.toggleSubtask(task, st.id),
              );
            }),
            if (totalSubtasks > 3) ...[
              const SizedBox(height: 4.0),
              Text('+${totalSubtasks - 3} more', style: TextStyle(fontSize: 12.0, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
            const SizedBox(height: 8.0),
          ],

          // Footer meta info & action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (task.noteId != null) ...[
                    const VyseraBadge(label: '📝 Linked Note', variant: VyseraBadgeVariant.primary),
                    const SizedBox(width: 6.0),
                  ],
                ],
              ),
              Row(
                children: [
                  VyseraIconButton(
                    icon: Icons.edit_outlined,
                    size: 18.0,
                    tooltip: 'Edit Task',
                    onPressed: () => _openCreateOrEditTaskDialog(context, ref, task),
                  ),
                  VyseraIconButton(
                    icon: Icons.delete_outline,
                    size: 18.0,
                    tooltip: 'Delete Task',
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

  Widget _buildGroupedSection(BuildContext context, WidgetRef ref, String label, List<TaskEntity> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VyseraSectionCard(
          title: '$label (${tasks.length})',
          child: Column(
            children: tasks
                .map((task) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildTaskCard(context, ref, task),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 16.0),
      ],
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

    if (state.isLoading && state.tasks.isEmpty) {
      return const AdaptivePadding(
        child: Column(
          children: [
            VyseraSkeletonLoader(height: 250.0),
            SizedBox(height: 12.0),
            VyseraSkeletonLoader(height: 250.0),
          ],
        ),
      );
    }

    if (state.error != null && state.tasks.isEmpty) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => ref.read(tasksNotifierProvider.notifier).loadTasks(),
        ),
      );
    }

    // ── HEADER + FILTERS + SEARCH ──
    Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16.0,
          runSpacing: 12.0,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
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
            Wrap(
              spacing: 8.0,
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

        // Search
        VyseraSearchField(
          placeholder: 'Search tasks by title or description...',
          onChanged: (val) => ref.read(tasksNotifierProvider.notifier).setSearchQuery(val),
        ),
        const SizedBox(height: 12.0),

        // Filters
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Status filter chips
              VyseraChip(
                label: 'All Status',
                isSelected: state.selectedStatusFilter == 'all',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('all'),
              ),
              const SizedBox(width: 8.0),
              VyseraChip(
                label: '📋 Todo',
                isSelected: state.selectedStatusFilter == 'todo',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('todo'),
              ),
              const SizedBox(width: 8.0),
              VyseraChip(
                label: '⏳ In Progress',
                isSelected: state.selectedStatusFilter == 'in_progress',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('in_progress'),
              ),
              const SizedBox(width: 8.0),
              VyseraChip(
                label: '✅ Done',
                isSelected: state.selectedStatusFilter == 'completed',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setStatusFilter('completed'),
              ),
              const SizedBox(width: 16.0),
              // Priority filter chips
              VyseraChip(
                label: 'All Priority',
                isSelected: state.selectedPriorityFilter == 'all',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setPriorityFilter('all'),
              ),
              const SizedBox(width: 8.0),
              VyseraChip(
                label: '🔴 Urgent',
                isSelected: state.selectedPriorityFilter == 'urgent',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setPriorityFilter('urgent'),
              ),
              const SizedBox(width: 8.0),
              VyseraChip(
                label: '🟠 High',
                isSelected: state.selectedPriorityFilter == 'high',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setPriorityFilter('high'),
              ),
              const SizedBox(width: 8.0),
              VyseraChip(
                label: '🟡 Medium',
                isSelected: state.selectedPriorityFilter == 'medium',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setPriorityFilter('medium'),
              ),
              const SizedBox(width: 8.0),
              VyseraChip(
                label: '🟢 Low',
                isSelected: state.selectedPriorityFilter == 'low',
                onTap: () => ref.read(tasksNotifierProvider.notifier).setPriorityFilter('low'),
              ),
              const SizedBox(width: 16.0),
              // Sort dropdown (bounded width — InputDecorator cannot be
              // unbounded inside a horizontal scroll view).
              SizedBox(
                width: 190.0,
                child: VyseraDropdown<String>(
                  label: 'Sort',
                  value: state.sortBy,
                  items: const [
                    DropdownMenuItem(value: 'newest', child: Text('Newest')),
                    DropdownMenuItem(value: 'priority', child: Text('Priority')),
                    DropdownMenuItem(value: 'due_date', child: Text('Due Date')),
                  ],
                  onChanged: (val) {
                    if (val != null) ref.read(tasksNotifierProvider.notifier).setSortBy(val);
                  },
                ),
              ),
              const SizedBox(width: 16.0),
              // Group by dropdown (bounded width).
              SizedBox(
                width: 190.0,
                child: VyseraDropdown<TaskGroupBy>(
                  label: 'Group',
                  value: state.groupBy,
                  items: const [
                    DropdownMenuItem(value: TaskGroupBy.none, child: Text('None')),
                    DropdownMenuItem(value: TaskGroupBy.status, child: Text('Status')),
                    DropdownMenuItem(value: TaskGroupBy.priority, child: Text('Priority')),
                  ],
                  onChanged: (val) {
                    if (val != null) ref.read(tasksNotifierProvider.notifier).setGroupBy(val);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );

    // ── MAIN CONTENT ──
    Widget content;
    if (state.filteredTasks.isEmpty) {
      content = VyseraEmptyState(
        icon: Icons.task_alt_outlined,
        title: 'No Tasks Found',
        description: 'No action items match your filters in "${activeSpace?.name ?? 'All Spaces'}".',
        ctaLabel: 'Create New Task',
        onCtaPressed: () => _openCreateOrEditTaskDialog(context, ref),
      );
    } else if (state.groupBy != TaskGroupBy.none) {
      // GROUPED VIEW
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: state.groupedTasks.entries
            .map((entry) => _buildGroupedSection(context, ref, entry.key, entry.value))
            .toList(),
      );
    } else if (state.viewMode == 'kanban' && isDesktopOrTablet) {
      // KANBAN 3 COLUMNS BOARD
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
      );
    } else {
      // LIST VIEW
      content = ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: state.filteredTasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12.0),
        itemBuilder: (context, index) {
          return _buildTaskCard(context, ref, state.filteredTasks[index]);
        },
      );
    }

    // ── RESPONSIVE LAYOUT ──
    if (isDesktopOrTablet && state.groupBy == TaskGroupBy.none && state.viewMode != 'kanban') {
      // MASTER-DETAIL: list left, selected task detail right
      final selectedTask = state.taskById(state.selectedTaskId) ?? state.filteredTasks.firstOrNull;
      return AdaptivePadding(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [header, const SizedBox(height: 16.0), content],
                ),
              ),
            ),
            const SizedBox(width: 24.0),
            Expanded(
              flex: 6,
              child: selectedTask == null
                  ? const VyseraEmptyState(
                      icon: Icons.task_alt_outlined,
                      title: 'Select a Task',
                      description: 'Choose a task from the left list to see details.',
                    )
                  : _TaskDetailPanel(task: selectedTask),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [header, const SizedBox(height: 16.0), content],
        ),
      ),
    );
  }
}

/// Compact detail panel used in the desktop/tablet master-detail layout.
class _TaskDetailPanel extends ConsumerWidget {
  final TaskEntity task;

  const _TaskDetailPanel({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(tasksNotifierProvider.notifier);
    final completedCount = task.subtasks.where((s) => s.completed).length;
    final totalSubtasks = task.subtasks.length;

    return VyseraSectionCard(
      title: task.title,
      subtitle: 'Last updated: ${task.updatedAt.toIso8601String().substring(0, 16)}',
      trailing: Row(
        children: [
          VyseraButton(
            label: 'Open',
            icon: Icons.open_in_new,
            size: VyseraButtonSize.sm,
            onPressed: () => context.go('/task-detail?id=${task.id}'),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6.0,
            children: [
              VyseraBadge(label: task.priority.name.toUpperCase(), variant: _panelPriorityVariant(task.priority)),
              VyseraBadge(label: task.status.name.toUpperCase(), variant: _panelStatusVariant(task.status)),
              if (task.dueDate != null && task.dueDate!.isNotEmpty)
                VyseraBadge(label: '📅 ${task.dueDate}', variant: VyseraBadgeVariant.neutral),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 12.0),
            Text(task.description, style: Theme.of(context).textTheme.bodyLarge),
          ],
          const SizedBox(height: 16.0),
          const VyseraDivider(),
          const SizedBox(height: 12.0),
          Text('Subtasks ($completedCount/$totalSubtasks)', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8.0),
          if (totalSubtasks == 0)
            Text('No subtasks yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ))
          else
            ...task.subtasks.map((st) {
              return VyseraCheckbox(
                label: st.title,
                value: st.completed,
                onChanged: (_) => notifier.toggleSubtask(task, st.id),
              );
            }),
        ],
      ),
    );
  }

  VyseraBadgeVariant _panelPriorityVariant(TaskPriority priority) {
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

  VyseraBadgeVariant _panelStatusVariant(TaskStatus status) {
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

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
