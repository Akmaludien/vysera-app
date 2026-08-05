import 'package:flutter/material.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../widgets/task_item_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  TaskPriority? _selectedPriority;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final mockTasks = [
      TaskEntity(
        id: 't1',
        title: 'Complete Phase 56-60 Flutter Migration',
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        createdAt: now,
        updatedAt: now,
      ),
      TaskEntity(
        id: 't2',
        title: 'Review PRD & Governance SOP',
        priority: TaskPriority.medium,
        status: TaskStatus.todo,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final filtered = _selectedPriority == null
        ? mockTasks
        : mockTasks.where((t) => t.priority == _selectedPriority).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks & Checklist'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_task_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedPriority == null,
                  onSelected: (_) => setState(() => _selectedPriority = null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('High Priority'),
                  selected: _selectedPriority == TaskPriority.high,
                  onSelected: (_) => setState(() => _selectedPriority = TaskPriority.high),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Medium'),
                  selected: _selectedPriority == TaskPriority.medium,
                  onSelected: (_) => setState(() => _selectedPriority = TaskPriority.medium),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                return TaskItemCard(task: filtered[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
