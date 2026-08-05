import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/spaces_providers.dart';

class SpaceDetailScreen extends ConsumerWidget {
  final String? spaceId;

  const SpaceDetailScreen({
    super.key,
    this.spaceId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(spacesNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);

    final space = state.spaces.firstWhere(
      (s) => s.id == spaceId,
      orElse: () => activeSpace ?? state.spaces.first,
    );

    final isActive = activeSpace?.id == space.id;

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BACK BUTTON & HEADER ---
            Row(
              children: [
                VyseraIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back to Spaces List',
                  onPressed: () => context.go('/spaces'),
                ),
                const SizedBox(width: 8.0),
                Text('Space Detail', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16.0),

            // --- SPACE HERO CARD ---
            VyseraSectionCard(
              title: '${space.icon} ${space.name}',
              subtitle: 'Category: ${space.category.name.toUpperCase()}',
              trailing: Wrap(
                spacing: 8.0,
                children: [
                  if (isActive)
                    const VyseraBadge(label: 'ACTIVE CONTEXT', variant: VyseraBadgeVariant.primary),
                  if (space.isFeatured)
                    const VyseraBadge(label: 'FEATURED', variant: VyseraBadgeVariant.warning),
                  VyseraBadge(label: space.category.name.toUpperCase(), variant: VyseraBadgeVariant.success),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    space.description.isEmpty ? 'Tidak ada deskripsi.' : space.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16.0),
                  const VyseraDivider(),
                  const SizedBox(height: 12.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Space ID: ${space.id}', style: const TextStyle(fontSize: 12.0, color: Colors.grey)),
                      Text('Created: ${space.createdAt.toIso8601String().substring(0, 10)}', style: const TextStyle(fontSize: 12.0, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 20.0),
                  Row(
                    children: [
                      if (!isActive)
                        VyseraButton(
                          label: 'Set as Active Context',
                          icon: Icons.check_circle_outline,
                          onPressed: () async {
                            await ref.read(spacesNotifierProvider.notifier).setActiveSpace(space);
                            if (context.mounted) {
                              VyseraToastService.show(
                                context,
                                message: 'Switched active space context to "${space.name}"',
                                type: VyseraToastType.success,
                              );
                            }
                          },
                        ),
                      const SizedBox(width: 12.0),
                      VyseraButton(
                        label: 'Delete Space',
                        variant: VyseraButtonVariant.danger,
                        onPressed: () {
                          VyseraDeleteDialog.show(
                            context,
                            itemName: space.name,
                            onDelete: () async {
                              await ref.read(spacesNotifierProvider.notifier).deleteSpace(space.id);
                              if (context.mounted) {
                                VyseraToastService.show(context, message: 'Space deleted', type: VyseraToastType.info);
                                context.go('/spaces');
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
