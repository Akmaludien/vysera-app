import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/productivity_providers.dart';

class ProductivityDashboardScreen extends ConsumerWidget {
  const ProductivityDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productivityNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifier = ref.read(productivityNotifierProvider.notifier);
    final isDesktop = Breakpoints.isDesktop(context);
    final isTablet = Breakpoints.isTablet(context);

    // Active Space Cascade Listener
    ref.listen(activeSpaceProvider, (prev, next) {
      notifier.loadProductivityData();
    });

    if (state.isLoading) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 300.0),
      );
    }

    if (state.error != null) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => notifier.loadProductivityData(),
        ),
      );
    }

    final dash = state.dashboardSummary;
    final weekly = state.weeklyAnalytics;
    final health = state.workspaceScore;

    final score = (dash['productivityScore'] as int?) ?? 88;
    final completionRate = (dash['completionRate'] as int?) ?? 33;
    final completedTasks = (dash['completedTasks'] as int?) ?? 1;
    final pendingTasks = (dash['pendingTasks'] as int?) ?? 2;
    final totalTasks = (dash['totalTasks'] as int?) ?? 3;
    final notesCount = (dash['notesCount'] as int?) ?? 2;
    final filesCount = (dash['filesCount'] as int?) ?? 3;
    final aiUsageCount = (dash['aiUsageCount'] as int?) ?? 2;
    final dailyActivityCount = (dash['dailyActivityCount'] as int?) ?? 5;
    final healthScore = (health['healthScore'] as int?) ?? 92;
    final healthStatus = (health['status'] as String?) ?? 'Optimal & Healthy 🟢';

    final trendList = (weekly['weeklyTrend'] as List<dynamic>?) ?? [];

    // Card 1: Productivity Score & Completion Rate
    Widget scoreCard = VyseraSectionCard(
      title: '📊 Overall Productivity Score',
      subtitle: 'Calculated workspace output telemetry',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$score%',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 32.0, color: Colors.indigo),
              ),
              VyseraBadge(label: '$completionRate% TASK COMPLETION', variant: VyseraBadgeVariant.success),
            ],
          ),
          const SizedBox(height: 12.0),
          VyseraProgressBar(value: score / 100.0),
          const SizedBox(height: 12.0),
          Text(
            'Completion velocity: $completedTasks finished out of $totalTasks total tasks in "${activeSpace?.name ?? 'All Spaces'}".',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );

    // Card 2: Metrics Summary Grid
    Widget metricsCard = VyseraSectionCard(
      title: '📈 Entity Telemetry & Counts',
      subtitle: 'Active workspace items breakdown',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildMetricTile(context, 'Completed Tasks', '$completedTasks', Icons.check_circle_outline, Colors.green)),
              const SizedBox(width: 12.0),
              Expanded(child: _buildMetricTile(context, 'Pending Tasks', '$pendingTasks', Icons.pending_actions, Colors.amber)),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(child: _buildMetricTile(context, 'Knowledge Notes', '$notesCount', Icons.description_outlined, Colors.indigo)),
              const SizedBox(width: 12.0),
              Expanded(child: _buildMetricTile(context, 'Files & Attachments', '$filesCount', Icons.folder_open, Colors.blue)),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(child: _buildMetricTile(context, 'AI Interaction Messages', '$aiUsageCount', Icons.auto_awesome, Colors.purple)),
              const SizedBox(width: 12.0),
              Expanded(child: _buildMetricTile(context, 'Daily Audit Actions', '$dailyActivityCount', Icons.history, Colors.teal)),
            ],
          ),
        ],
      ),
    );

    // Card 3: Weekly Trend Analytics
    Widget trendCard = VyseraSectionCard(
      title: '📅 Weekly Productivity Trend',
      subtitle: 'Daily activity & task completion velocity',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: trendList.map((item) {
                final day = item['day'] as String;
                final tasks = item['tasks'] as int;
                final activities = item['activities'] as int;

                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: VyseraCard(
                    isBento: false,
                    child: SizedBox(
                      width: 70.0,
                      child: Column(
                        children: [
                          Text(day, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0)),
                          const SizedBox(height: 8.0),
                          Icon(Icons.bar_chart, size: 28.0, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 8.0),
                          VyseraBadge(label: '$activities act', variant: VyseraBadgeVariant.neutral),
                          const SizedBox(height: 4.0),
                          Text('$tasks tsk', style: const TextStyle(fontSize: 10.0, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12.0),
          const VyseraDivider(),
          const SizedBox(height: 8.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Peak Activity Day:', style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold)),
              Text((weekly['peakDay'] as String?) ?? 'Thursday', style: const TextStyle(fontSize: 12.0)),
            ],
          ),
        ],
      ),
    );

    // Card 4: Workspace Health Score
    Widget healthCard = VyseraSectionCard(
      title: '💚 Workspace Health Telemetry',
      subtitle: 'System optimization & stale data monitoring',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$healthScore / 100',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 28.0, color: Color(0xFF10B981)),
              ),
              VyseraBadge(label: healthStatus, variant: VyseraBadgeVariant.success),
            ],
          ),
          const SizedBox(height: 12.0),
          const VyseraProgressBar(value: 0.92),
          const SizedBox(height: 12.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Overdue Urgent Tasks:', style: TextStyle(fontSize: 12.0)),
              VyseraBadge(label: '${health['overdueTasksCount'] ?? 0}', variant: VyseraBadgeVariant.warning),
            ],
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('📊 Dashboard Analytics & Productivity', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 4.0),
                    Text(
                      activeSpace != null
                          ? 'Productivity Analytics in Space: ${activeSpace.icon} ${activeSpace.name}'
                          : 'Global Workspace Telemetry & Trends',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                VyseraButton(
                  label: 'Refresh Analytics',
                  icon: Icons.refresh,
                  onPressed: () => notifier.refresh(),
                ),
              ],
            ),
            const SizedBox(height: 24.0),

            // Bento Grid (Desktop) vs 2 Column (Tablet) vs Single Column (Mobile)
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        scoreCard,
                        const SizedBox(height: 20.0),
                        trendCard,
                      ],
                    ),
                  ),
                  const SizedBox(width: 20.0),
                  Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        metricsCard,
                        const SizedBox(height: 20.0),
                        healthCard,
                      ],
                    ),
                  ),
                ],
              )
            else if (isTablet)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        scoreCard,
                        const SizedBox(height: 16.0),
                        metricsCard,
                      ],
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      children: [
                        trendCard,
                        const SizedBox(height: 16.0),
                        healthCard,
                      ],
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  scoreCard,
                  const SizedBox(height: 16.0),
                  metricsCard,
                  const SizedBox(height: 16.0),
                  trendCard,
                  const SizedBox(height: 16.0),
                  healthCard,
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(BuildContext context, String label, String value, IconData icon, Color color) {
    return VyseraCard(
      isBento: false,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20.0, color: color),
          ),
          const SizedBox(width: 12.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0)),
              Text(label, style: const TextStyle(fontSize: 11.0, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}
