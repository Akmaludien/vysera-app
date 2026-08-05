import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/today_dashboard_providers.dart';

class TodayDashboardScreen extends ConsumerWidget {
  const TodayDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSpace = ref.watch(activeSpaceProvider);
    final tasksAsync = ref.watch(todayTasksProvider);
    final notesAsync = ref.watch(todayNotesProvider);
    final filesAsync = ref.watch(todayFilesProvider);
    final calendarAsync = ref.watch(todayCalendarEventsProvider);
    final productivityAsync = ref.watch(todayProductivitySummaryProvider);

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER TITLE & ACTIVE SPACE ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '⚡ Today Dashboard',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      activeSpace != null
                          ? 'Active Context: ${activeSpace.icon} ${activeSpace.name}'
                          : 'Active Context: All Workspace Spaces',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                VyseraButton(
                  label: 'Quick Capture',
                  icon: Icons.flash_on,
                  size: VyseraButtonSize.sm,
                  onPressed: () {
                    VyseraToastService.show(
                      context,
                      message: 'Quick Capture shortcut activated',
                      type: VyseraToastType.info,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24.0),

            // --- BENTO GRID LAYOUT (8 REUSABLE BENTO CARDS) ---
            BentoGridLayout(
              children: [
                // 1. AI DAILY BRIEFING CARD
                VyseraSectionCard(
                  title: '🤖 AI Daily Briefing',
                  subtitle: 'Workspace Context Snapshot',
                  trailing: const VyseraBadge(label: 'AI ACTIVE', variant: VyseraBadgeVariant.primary),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good morning! You have 2 focus action items due today in "${activeSpace?.name ?? 'All Spaces'}".',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12.0),
                      VyseraButton(
                        label: 'Ask AI Assistant',
                        variant: VyseraButtonVariant.outline,
                        size: VyseraButtonSize.sm,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                // 2. PRODUCTIVITY SUMMARY CARD
                VyseraSectionCard(
                  title: '📈 Productivity Summary',
                  subtitle: 'Daily Completion Rate',
                  child: productivityAsync.when(
                    data: (prod) {
                      final score = prod['productivityScore'] as int;
                      final total = prod['totalTasks'] as int;
                      final completed = prod['completedTasks'] as int;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Progress Score: $score%', style: const TextStyle(fontWeight: FontWeight.bold)),
                              VyseraBadge(
                                label: '$completed/$total Done',
                                variant: score > 50 ? VyseraBadgeVariant.success : VyseraBadgeVariant.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12.0),
                          VyseraProgressBar(value: score / 100.0),
                        ],
                      );
                    },
                    loading: () => const VyseraSkeletonLoader(height: 40.0),
                    error: (err, stack) => VyseraErrorState(message: err.toString()),
                  ),
                ),

                // 3. FOCUS TODAY CARD (TASKS)
                VyseraSectionCard(
                  title: '✅ Focus Today',
                  subtitle: 'Urgent & High Priority Items',
                  child: tasksAsync.when(
                    data: (tasks) {
                      if (tasks.isEmpty) {
                        return const VyseraEmptyState(
                          title: 'No Tasks Due Today',
                          description: 'All focus action items are completed.',
                        );
                      }
                      final focusTask = tasks.first;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              VyseraCheckbox(
                                label: '',
                                value: focusTask.isCompleted,
                                onChanged: (val) {},
                              ),
                              Expanded(
                                child: Text(
                                  focusTask.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    decoration: focusTask.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ),
                              VyseraBadge(
                                label: focusTask.priority.name.toUpperCase(),
                                variant: focusTask.priority == TaskPriority.urgent
                                    ? VyseraBadgeVariant.danger
                                    : VyseraBadgeVariant.warning,
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                    loading: () => const VyseraSkeletonLoader(height: 40.0),
                    error: (err, stack) => VyseraErrorState(message: err.toString()),
                  ),
                ),

                // 4. UPCOMING CALENDAR CARD
                VyseraSectionCard(
                  title: '📅 Upcoming Calendar',
                  subtitle: 'Scheduled Meetings & Events',
                  child: calendarAsync.when(
                    data: (events) {
                      if (events.isEmpty) {
                        return const VyseraEmptyState(
                          title: 'No Upcoming Events',
                          description: 'Your schedule is clear for today.',
                        );
                      }
                      final evt = events.first;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(evt.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4.0),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 14.0),
                              const SizedBox(width: 4.0),
                              Text(evt.location, style: const TextStyle(fontSize: 12.0)),
                            ],
                          ),
                        ],
                      );
                    },
                    loading: () => const VyseraSkeletonLoader(height: 40.0),
                    error: (err, stack) => VyseraErrorState(message: err.toString()),
                  ),
                ),

                // 5. PENDING NOTIFICATIONS CARD
                VyseraSectionCard(
                  title: '🔔 Reminders & Notifications',
                  subtitle: 'Pending Alerts',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Row(
                        children: [
                          VyseraBadge(label: 'REMINDER', variant: VyseraBadgeVariant.warning),
                          SizedBox(width: 8.0),
                          Expanded(child: Text('Review Q4 Blueprint before 5 PM', style: TextStyle(fontSize: 13.0))),
                        ],
                      ),
                    ],
                  ),
                ),

                // 6. RECENT NOTES CARD
                VyseraSectionCard(
                  title: '📝 Recent Notes',
                  subtitle: 'Pinned & Updated Notes',
                  child: notesAsync.when(
                    data: (notes) {
                      if (notes.isEmpty) {
                        return const VyseraEmptyState(
                          title: 'No Notes Found',
                          description: 'No active notes in this space.',
                        );
                      }
                      final note = notes.first;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (note.isPinned) const Icon(Icons.push_pin, size: 14.0, color: Colors.amber),
                            ],
                          ),
                          const SizedBox(height: 4.0),
                          Text(note.content, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.0)),
                        ],
                      );
                    },
                    loading: () => const VyseraSkeletonLoader(height: 40.0),
                    error: (err, stack) => VyseraErrorState(message: err.toString()),
                  ),
                ),

                // 7. RECENT FILES CARD
                VyseraSectionCard(
                  title: '📁 Recent Files',
                  subtitle: 'Space Attachments',
                  child: filesAsync.when(
                    data: (files) {
                      if (files.isEmpty) {
                        return const VyseraEmptyState(
                          title: 'No Files Uploaded',
                          description: 'No attachments in this space.',
                        );
                      }
                      final file = files.first;
                      return Row(
                        children: [
                          const Icon(Icons.insert_drive_file, color: Colors.indigo),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(file.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0)),
                                Text('.${file.extension.toUpperCase()}', style: const TextStyle(fontSize: 11.0, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const VyseraSkeletonLoader(height: 40.0),
                    error: (err, stack) => VyseraErrorState(message: err.toString()),
                  ),
                ),

                // 8. RECENT ACTIVITY TIMELINE CARD
                VyseraSectionCard(
                  title: '⚡ Activity Feed',
                  subtitle: 'Recent Audit Trail',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('• Switched Active Context to Q4 Strategy', style: TextStyle(fontSize: 12.0)),
                      SizedBox(height: 4.0),
                      Text('• Updated Task: Finalize Today Dashboard', style: TextStyle(fontSize: 12.0)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
