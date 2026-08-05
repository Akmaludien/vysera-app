import 'package:flutter/material.dart';
import '../../../core/domain/entities/task_entity.dart';

class TaskItemCard extends StatelessWidget {
  final TaskEntity task;
  final ValueChanged<bool?>? onToggleCompleted;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TaskItemCard({
    super.key,
    required this.task,
    this.onToggleCompleted,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDone = task.status == TaskStatus.completed;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: isDone
          ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2)
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Checkbox(
          value: isDone,
          onChanged: onToggleCompleted,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        title: Text(
          task.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isDone ? FontWeight.normal : FontWeight.w600,
            decoration: isDone ? TextDecoration.lineThrough : null,
            color: isDone ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onSurface,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: task.description.isNotEmpty
            ? Text(
                task.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPriorityBadge(context, task.priority),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                color: theme.colorScheme.error,
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(BuildContext context, TaskPriority priority) {
    final theme = Theme.of(context);
    Color color;
    String label;

    switch (priority) {
      case TaskPriority.urgent:
      case TaskPriority.high:
        color = Colors.red;
        label = 'HIGH';
        break;
      case TaskPriority.medium:
        color = Colors.orange;
        label = 'MED';
        break;
      case TaskPriority.low:
      default:
        color = Colors.green;
        label = 'LOW';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
