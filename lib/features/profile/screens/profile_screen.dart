import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showEditProfileModal(BuildContext context, WidgetRef ref) {
    final state = ref.read(profileNotifierProvider);
    final profile = state.profile;

    final nameController = TextEditingController(text: profile.name);
    final bioController = TextEditingController(text: profile.bio);
    final avatarController = TextEditingController(text: profile.avatarUrl);
    final roleController = TextEditingController(text: profile.role);

    VyseraGenericModal.show(
      context,
      title: '✏️ Edit Profile Identity',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VyseraTextField(
            label: 'Full Name',
            placeholder: 'e.g. Akmal',
            controller: nameController,
          ),
          const SizedBox(height: 12.0),
          VyseraTextField(
            label: 'Role Title',
            placeholder: 'e.g. Workspace Architect',
            controller: roleController,
          ),
          const SizedBox(height: 12.0),
          VyseraTextField(
            label: 'Bio / Description',
            placeholder: 'Brief bio about your focus area...',
            controller: bioController,
            maxLines: 3,
          ),
          const SizedBox(height: 12.0),
          VyseraTextField(
            label: 'Avatar Image URL',
            placeholder: 'https://...',
            controller: avatarController,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        VyseraButton(
          label: 'Save Profile',
          onPressed: () async {
            final name = nameController.text.trim();
            if (name.isEmpty) {
              VyseraToastService.show(context, message: 'Name cannot be empty', type: VyseraToastType.warning);
              return;
            }

            Navigator.of(context).pop();
            final ok = await ref.read(profileNotifierProvider.notifier).updateProfile(
                  name: name,
                  bio: bioController.text.trim(),
                  avatarUrl: avatarController.text.trim(),
                  role: roleController.text.trim(),
                );

            if (context.mounted && ok) {
              VyseraToastService.show(context, message: 'Profile updated successfully!', type: VyseraToastType.success);
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileNotifierProvider);
    final isDesktopOrTablet = !Breakpoints.isMobile(context);

    if (state.isLoading) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 300.0),
      );
    }

    final profile = state.profile;
    final summary = state.summary;

    final totalTasks = (summary['totalTasks'] as int?) ?? 0;
    final completedTasks = (summary['completedTasks'] as int?) ?? 0;
    final activeTasks = (summary['activeTasks'] as int?) ?? 0;
    final totalNotes = (summary['totalNotes'] as int?) ?? 0;
    final totalFiles = (summary['totalFiles'] as int?) ?? 0;
    final totalSpaces = (summary['totalSpaces'] as int?) ?? 0;
    final prodScore = (summary['productivityScore'] as int?) ?? 88;
    final activeSpace = (summary['activeSpaceName'] as String?) ?? 'Q4 Product Strategy';
    final storageMB = (((summary['totalStorageBytes'] as int?) ?? 5592000) / (1024 * 1024)).toStringAsFixed(2);

    final taskProgressRatio = totalTasks > 0 ? (completedTasks / totalTasks) : 0.0;

    // Identity Card
    Widget identityCard = VyseraSectionCard(
      title: '👤 Identity & Workspace Role',
      subtitle: 'Personal profile & credentials',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VyseraAvatar(
                name: profile.name,
                imageUrl: profile.avatarUrl.isNotEmpty ? profile.avatarUrl : null,
                radius: 36.0,
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          profile.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
                        ),
                        const SizedBox(width: 8.0),
                        VyseraBadge(label: profile.role, variant: VyseraBadgeVariant.primary),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      profile.email,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      'Joined: ${profile.joinedDate}',
                      style: const TextStyle(fontSize: 12.0, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              VyseraButton(
                label: 'Edit Profile',
                icon: Icons.edit,
                variant: VyseraButtonVariant.outline,
                onPressed: () => _showEditProfileModal(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          const VyseraDivider(),
          const SizedBox(height: 12.0),
          Text(
            profile.bio.isEmpty ? 'No bio provided.' : profile.bio,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );

    // Workspace Summary Card
    Widget workspaceCard = VyseraSectionCard(
      title: '🌌 Workspace Overview',
      subtitle: 'Active scope & entity telemetry',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Active Space Scope:', style: TextStyle(fontWeight: FontWeight.bold)),
              VyseraBadge(label: activeSpace, variant: VyseraBadgeVariant.success),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricItem(context, 'Spaces', '$totalSpaces', Icons.grid_view),
              _buildMetricItem(context, 'Tasks', '$totalTasks', Icons.task_alt),
              _buildMetricItem(context, 'Notes', '$totalNotes', Icons.description),
              _buildMetricItem(context, 'Files', '$totalFiles', Icons.folder),
            ],
          ),
        ],
      ),
    );

    // Productivity & Task Statistics Card
    Widget statsCard = VyseraSectionCard(
      title: '📈 Productivity & Task Velocity',
      subtitle: 'Task completion ratio & AI interactions',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Task Completion Rate ($completedTasks / $totalTasks)'),
              Text('${(taskProgressRatio * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8.0),
          VyseraProgressBar(value: taskProgressRatio),
          const SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Active Focus Tasks:'),
              VyseraBadge(label: '$activeTasks Pending', variant: VyseraBadgeVariant.warning),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Overall AI Productivity Score:'),
              VyseraBadge(label: '$prodScore%', variant: VyseraBadgeVariant.primary),
            ],
          ),
        ],
      ),
    );

    // Storage & System Telemetry Card
    Widget storageCard = VyseraSectionCard(
      title: '💾 Storage & Application Telemetry',
      subtitle: 'Disk usage & system version',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Workspace Disk Usage:'),
              Text('$storageMB MB ($totalFiles files)', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12.0),
          const VyseraDivider(),
          const SizedBox(height: 12.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('App Version:'),
              VyseraBadge(label: profile.appVersion, variant: VyseraBadgeVariant.neutral),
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
            // Header
            Text('👤 User Profile & Identity', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 4.0),
            Text(
              'Manage your credentials, role, and workspace metrics.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24.0),

            // Responsive 2-Column Desktop/Tablet vs 1-Column Mobile
            if (isDesktopOrTablet)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        identityCard,
                        const SizedBox(height: 16.0),
                        workspaceCard,
                      ],
                    ),
                  ),
                  const SizedBox(width: 20.0),
                  Expanded(
                    child: Column(
                      children: [
                        statsCard,
                        const SizedBox(height: 16.0),
                        storageCard,
                      ],
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  identityCard,
                  const SizedBox(height: 16.0),
                  workspaceCard,
                  const SizedBox(height: 16.0),
                  statsCard,
                  const SizedBox(height: 16.0),
                  storageCard,
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24.0, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4.0),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0)),
        Text(label, style: const TextStyle(fontSize: 11.0, color: Colors.grey)),
      ],
    );
  }
}
