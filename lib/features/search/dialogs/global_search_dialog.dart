import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/search_result_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/search_providers.dart';

class GlobalSearchDialog extends ConsumerWidget {
  const GlobalSearchDialog({super.key});

  static void show(BuildContext context) {
    VyseraGenericModal.show(
      context,
      title: '🔍 Global Search & Quick Command (Ctrl+K)',
      child: const GlobalSearchDialog(),
    );
  }

  IconData _getTypeIcon(SearchResultType type) {
    switch (type) {
      case SearchResultType.space:
        return Icons.grid_view;
      case SearchResultType.task:
        return Icons.task_alt;
      case SearchResultType.note:
        return Icons.description;
      case SearchResultType.file:
        return Icons.folder_open;
      case SearchResultType.calendar:
        return Icons.calendar_month;
    }
  }

  VyseraBadgeVariant _getTypeBadgeVariant(SearchResultType type) {
    switch (type) {
      case SearchResultType.space:
        return VyseraBadgeVariant.primary;
      case SearchResultType.task:
        return VyseraBadgeVariant.warning;
      case SearchResultType.note:
        return VyseraBadgeVariant.success;
      case SearchResultType.file:
        return VyseraBadgeVariant.neutral;
      case SearchResultType.calendar:
        return VyseraBadgeVariant.danger;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifier = ref.read(searchNotifierProvider.notifier);

    // Active Space Cascade Listener
    ref.listen(activeSpaceProvider, (prev, next) {
      notifier.executeSearch();
    });

    return SizedBox(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Real-time Search Field
          VyseraSearchField(
            placeholder: 'Search spaces, tasks, notes, files, calendar... (Ctrl+K)',
            onChanged: (val) => notifier.setQuery(val),
          ),
          const SizedBox(height: 12.0),

          // Scope Filters Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                VyseraChip(
                  label: 'All Scopes',
                  isSelected: state.typeFilter == null,
                  onTap: () => notifier.setTypeFilter(null),
                ),
                const SizedBox(width: 6.0),
                VyseraChip(
                  label: '🚀 Spaces',
                  isSelected: state.typeFilter == SearchResultType.space,
                  onTap: () => notifier.setTypeFilter(SearchResultType.space),
                ),
                const SizedBox(width: 6.0),
                VyseraChip(
                  label: '📋 Tasks',
                  isSelected: state.typeFilter == SearchResultType.task,
                  onTap: () => notifier.setTypeFilter(SearchResultType.task),
                ),
                const SizedBox(width: 6.0),
                VyseraChip(
                  label: '📝 Notes',
                  isSelected: state.typeFilter == SearchResultType.note,
                  onTap: () => notifier.setTypeFilter(SearchResultType.note),
                ),
                const SizedBox(width: 6.0),
                VyseraChip(
                  label: '📁 Files',
                  isSelected: state.typeFilter == SearchResultType.file,
                  onTap: () => notifier.setTypeFilter(SearchResultType.file),
                ),
                const SizedBox(width: 6.0),
                VyseraChip(
                  label: '📅 Calendar',
                  isSelected: state.typeFilter == SearchResultType.calendar,
                  onTap: () => notifier.setTypeFilter(SearchResultType.calendar),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12.0),

          // Recent Searches History
          if (state.recentSearches.isNotEmpty) ...[
            Row(
              children: [
                const Text('Recent Searches:', style: TextStyle(fontSize: 11.0, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(width: 8.0),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: state.recentSearches.map((history) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6.0),
                          child: VyseraChip(
                            label: history,
                            onTap: () => notifier.setQuery(history),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
          ],

          const VyseraDivider(),
          const SizedBox(height: 12.0),

          // Results List
          if (state.isLoading)
            const VyseraSkeletonLoader(height: 120.0)
          else if (state.error != null)
            VyseraErrorState(message: state.error!, onRetry: () => notifier.executeSearch())
          else if (state.results.isEmpty)
            VyseraEmptyState(
              icon: Icons.search_off,
              title: 'No Matching Results',
              description: 'No items match query "${state.query}" in "${activeSpace?.name ?? 'All Spaces'}".',
            )
          else
            SizedBox(
              height: 300.0,
              child: ListView.separated(
                itemCount: state.results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                itemBuilder: (context, index) {
                  final res = state.results[index];

                  return VyseraCard(
                    isBento: false,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.go(res.routeUrl);
                      VyseraToastService.show(
                        context,
                        message: 'Navigated to ${res.title}',
                        type: VyseraToastType.info,
                      );
                    },
                    child: Row(
                      children: [
                        Icon(_getTypeIcon(res.type), color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      res.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                                    ),
                                  ),
                                  VyseraBadge(
                                    label: res.type.name.toUpperCase(),
                                    variant: _getTypeBadgeVariant(res.type),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                res.snippet,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
