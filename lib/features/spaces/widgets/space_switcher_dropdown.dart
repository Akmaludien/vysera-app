import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/space_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/spaces_providers.dart';

class SpaceSwitcherDropdown extends ConsumerWidget {
  final ValueChanged<SpaceEntity>? onSpaceSelected;

  const SpaceSwitcherDropdown({
    super.key,
    this.onSpaceSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacesState = ref.watch(spacesNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final theme = Theme.of(context);

    if (spacesState.isLoading) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final currentSpace = activeSpace ?? (spacesState.spaces.isNotEmpty ? spacesState.spaces.first : null);

    return PopupMenuButton<SpaceEntity>(
      tooltip: 'Switch Space',
      offset: const Offset(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (space) {
        ref.read(spacesNotifierProvider.notifier).setActiveSpace(space);
        if (onSpaceSelected != null) {
          onSpaceSelected!(space);
        }
      },
      itemBuilder: (context) {
        return spacesState.spaces.map((space) {
          final isSelected = space.id == currentSpace?.id;
          return PopupMenuItem<SpaceEntity>(
            value: space,
            child: Row(
              children: [
                Text(
                  space.icon,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        space.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (space.description.isNotEmpty)
                        Text(
                          space.description,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
              ],
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currentSpace?.icon ?? '🚀',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                currentSpace?.name ?? 'Select Space',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
