import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/space_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/spaces_providers.dart';

class SpacesListScreen extends ConsumerWidget {
  const SpacesListScreen({super.key});

  void _openCreateOrEditSpaceDialog(BuildContext context, WidgetRef ref, [SpaceEntity? spaceToEdit]) {
    final nameController = TextEditingController(text: spaceToEdit?.name ?? '');
    final descController = TextEditingController(text: spaceToEdit?.description ?? '');
    final iconController = TextEditingController(text: spaceToEdit?.icon ?? '🚀');
    SpaceCategory selectedCategory = spaceToEdit?.category ?? SpaceCategory.work;
    bool isFeatured = spaceToEdit?.isFeatured ?? false;

    VyseraGenericModal.show(
      context,
      title: spaceToEdit == null ? '✨ Create New Space' : '✏️ Edit Space: ${spaceToEdit.name}',
      child: StatefulBuilder(
        builder: (ctx, setStateModal) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VyseraTextField(
                label: 'Space Name',
                placeholder: 'e.g. Q4 Strategy, Well-being...',
                controller: nameController,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Description',
                placeholder: 'Goal, scope, or background...',
                controller: descController,
                maxLines: 2,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Icon (Emoji)',
                placeholder: '🚀',
                controller: iconController,
              ),
              const SizedBox(height: 12.0),
              VyseraDropdown<SpaceCategory>(
                label: 'Category',
                value: selectedCategory,
                items: SpaceCategory.values
                    .map((c) => DropdownMenuItem(value: c, child: Text(c.name.toUpperCase())))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setStateModal(() => selectedCategory = val);
                },
              ),
              const SizedBox(height: 12.0),
              VyseraSwitch(
                label: 'Featured Space Context',
                value: isFeatured,
                onChanged: (val) => setStateModal(() => isFeatured = val),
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
          label: spaceToEdit == null ? 'Create Space' : 'Save Changes',
          onPressed: () async {
            final name = nameController.text.trim();
            if (name.isEmpty) {
              VyseraToastService.show(context, message: 'Space name is required', type: VyseraToastType.warning);
              return;
            }

            Navigator.of(context).pop();
            final notifier = ref.read(spacesNotifierProvider.notifier);

            if (spaceToEdit == null) {
              final ok = await notifier.createSpace(
                name: name,
                description: descController.text.trim(),
                icon: iconController.text.trim(),
                color: '#4F46E5',
                category: selectedCategory,
                isFeatured: isFeatured,
              );
              if (context.mounted && ok) {
                VyseraToastService.show(context, message: 'Space "$name" created successfully!', type: VyseraToastType.success);
              }
            } else {
              final updated = SpaceEntity(
                id: spaceToEdit.id,
                name: name,
                description: descController.text.trim(),
                icon: iconController.text.trim(),
                color: spaceToEdit.color,
                category: selectedCategory,
                isFeatured: isFeatured,
                createdAt: spaceToEdit.createdAt,
                updatedAt: DateTime.now(),
              );
              final ok = await notifier.updateSpace(updated);
              if (context.mounted && ok) {
                VyseraToastService.show(context, message: 'Space "$name" updated!', type: VyseraToastType.success);
              }
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(spacesNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);

    if (state.isLoading) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 200.0),
      );
    }

    if (state.error != null) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => ref.read(spacesNotifierProvider.notifier).loadSpaces(),
        ),
      );
    }

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- TOP CONTROL BAR ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🌌 Workspace Spaces', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 4.0),
                    Text(
                      'Manage contextual focus areas & project boundaries.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                VyseraButton(
                  label: 'New Space',
                  icon: Icons.add,
                  onPressed: () => _openCreateOrEditSpaceDialog(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // --- FILTERS & SEARCH ROW ---
            Row(
              children: [
                Expanded(
                  child: VyseraSearchField(
                    placeholder: 'Search spaces by name or description...',
                    onChanged: (val) => ref.read(spacesNotifierProvider.notifier).setSearchQuery(val),
                  ),
                ),
                const SizedBox(width: 16.0),
                Wrap(
                  spacing: 8.0,
                  children: [
                    VyseraChip(
                      label: 'All',
                      isSelected: state.selectedCategory == 'all',
                      onTap: () => ref.read(spacesNotifierProvider.notifier).setSelectedCategory('all'),
                    ),
                    VyseraChip(
                      label: '💼 Work',
                      isSelected: state.selectedCategory == 'work',
                      onTap: () => ref.read(spacesNotifierProvider.notifier).setSelectedCategory('work'),
                    ),
                    VyseraChip(
                      label: '🌿 Personal',
                      isSelected: state.selectedCategory == 'personal',
                      onTap: () => ref.read(spacesNotifierProvider.notifier).setSelectedCategory('personal'),
                    ),
                    VyseraChip(
                      label: '🎓 Study',
                      isSelected: state.selectedCategory == 'study',
                      onTap: () => ref.read(spacesNotifierProvider.notifier).setSelectedCategory('study'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24.0),

            // --- SPACES GRID OR EMPTY STATE ---
            if (state.filteredSpaces.isEmpty)
              VyseraEmptyState(
                icon: Icons.grid_view_outlined,
                title: 'No Spaces Found',
                description: 'No spaces match filter "${state.selectedCategory.toUpperCase()}".',
                ctaLabel: 'Create New Space',
                onCtaPressed: () => _openCreateOrEditSpaceDialog(context, ref),
              )
            else
              BentoGridLayout(
                children: state.filteredSpaces.map((space) {
                  final isActive = activeSpace?.id == space.id;

                  return VyseraSectionCard(
                    title: '${space.icon} ${space.name}',
                    subtitle: 'Category: ${space.category.name.toUpperCase()}',
                    trailing: Wrap(
                      spacing: 4.0,
                      children: [
                        if (isActive)
                          const VyseraBadge(label: 'ACTIVE CONTEXT', variant: VyseraBadgeVariant.primary),
                        if (space.isFeatured)
                          const VyseraBadge(label: 'FEATURED', variant: VyseraBadgeVariant.warning),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          space.description.isEmpty ? 'Tidak ada deskripsi.' : space.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                if (!isActive)
                                  VyseraButton(
                                    label: 'Set Active',
                                    variant: VyseraButtonVariant.secondary,
                                    size: VyseraButtonSize.sm,
                                    onPressed: () async {
                                      await ref.read(spacesNotifierProvider.notifier).setActiveSpace(space);
                                      if (context.mounted) {
                                        VyseraToastService.show(
                                          context,
                                          message: 'Active context switched to "${space.name}"',
                                          type: VyseraToastType.success,
                                        );
                                      }
                                    },
                                  ),
                                const SizedBox(width: 8.0),
                                VyseraButton(
                                  label: 'Edit',
                                  variant: VyseraButtonVariant.outline,
                                  size: VyseraButtonSize.sm,
                                  onPressed: () => _openCreateOrEditSpaceDialog(context, ref, space),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                VyseraIconButton(
                                  icon: Icons.delete_outline,
                                  tooltip: 'Delete Space',
                                  onPressed: () {
                                    VyseraDeleteDialog.show(
                                      context,
                                      itemName: space.name,
                                      onDelete: () async {
                                        await ref.read(spacesNotifierProvider.notifier).deleteSpace(space.id);
                                        if (context.mounted) {
                                          VyseraToastService.show(
                                            context,
                                            message: 'Space "${space.name}" deleted',
                                            type: VyseraToastType.info,
                                          );
                                        }
                                      },
                                    );
                                  },
                                ),
                                VyseraButton(
                                  label: 'Detail →',
                                  variant: VyseraButtonVariant.ghost,
                                  size: VyseraButtonSize.sm,
                                  onPressed: () {
                                    context.go('/space-detail?id=${space.id}');
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
