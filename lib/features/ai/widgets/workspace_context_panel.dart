import 'package:flutter/material.dart';
import '../../../shared/shared.dart';
import '../../../core/hermes/models/hermes_context.dart';

/// Workspace Context panel — shows the injected context (Active Space, tasks,
/// notes, files, calendar, activity, productivity) for the AI Assistant Hub.
class WorkspaceContextPanel extends StatelessWidget {
  final HermesContext? context;

  const WorkspaceContextPanel({super.key, this.context});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctx = this.context;

    return VyseraSectionCard(
      title: '🧠 Workspace Context',
      subtitle: ctx?.activeSpace != null
          ? '${ctx!.activeSpace!.icon} ${ctx.activeSpace!.name}'
          : 'All Spaces Scope',
      child: ctx == null
          ? const VyseraSkeletonLoader(height: 80.0)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _statRow(context, Icons.task_alt_outlined, 'Tasks', ctx.activeTasks.length),
                const SizedBox(height: 8.0),
                _statRow(context, Icons.description_outlined, 'Notes', ctx.recentNotes.length),
                const SizedBox(height: 8.0),
                _statRow(context, Icons.folder_open_outlined, 'Files', ctx.recentFiles.length),
                const SizedBox(height: 8.0),
                _statRow(context, Icons.calendar_month_outlined, 'Events', ctx.upcomingEvents.length),
                const SizedBox(height: 8.0),
                _statRow(context, Icons.bolt_outlined, 'Activities', ctx.recentActivities.length),
                const SizedBox(height: 12.0),
                const VyseraDivider(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Productivity Score:', style: TextStyle(fontSize: 12.0)),
                    VyseraBadge(
                      label: '${ctx.productivitySummary['productivityScore'] ?? 85}%',
                      variant: VyseraBadgeVariant.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                // Compact list of active tasks (top 3)
                if (ctx.activeTasks.isNotEmpty) ...[
                  Text('Active Tasks', style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6.0),
                  for (final t in ctx.activeTasks.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Row(
                        children: [
                          Icon(t.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                              size: 14.0, color: t.isCompleted ? Colors.green : Colors.grey),
                          const SizedBox(width: 6.0),
                          Expanded(
                            child: Text(
                              t.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
    );
  }

  Widget _statRow(BuildContext context, IconData icon, String label, int count) {
    return Row(
      children: [
        Icon(icon, size: 16.0, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 8.0),
        Text(label, style: const TextStyle(fontSize: 12.0)),
        const Spacer(),
        VyseraBadge(label: '$count', variant: VyseraBadgeVariant.neutral),
      ],
    );
  }
}
