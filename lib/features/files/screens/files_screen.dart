import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/file_entity.dart';
import '../../../core/domain/entities/activity_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../engine/file_preview_engine.dart';
import '../providers/files_providers.dart';
import '../widgets/file_form_dialog.dart';
import '../widgets/file_preview_widget.dart';

/// Files Screen — full Files & Assets Manager.
///
/// Includes CRUD file metadata, realtime search, category/tag/type filters,
/// Active Space filtering, sorting (Newest/Oldest/Name/Size), type-based
/// preview, size info, extension badge, delete confirmation, toast feedback,
/// empty state, skeleton loading, and responsive Desktop/Tablet/Mobile.
class FilesScreen extends ConsumerWidget {
  const FilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(filesNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifier = ref.read(filesNotifierProvider.notifier);
    final isMobile = Breakpoints.isMobile(context);

    // Reactive Space Filter Cascade
    ref.listen(activeSpaceProvider, (prev, next) {
      notifier.loadFiles();
    });

    if (state.isLoading && state.files.isEmpty) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 300.0),
      );
    }

    if (state.error != null && state.files.isEmpty) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => notifier.loadFiles(),
        ),
      );
    }

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, ref, state, activeSpace?.name, activeSpace?.icon),
            const SizedBox(height: 16.0),
            _buildControls(context, ref, state),
            const SizedBox(height: 16.0),
            if (state.selectedTag != null || state.selectedFileType != null)
              _buildActiveFilterChips(context, ref, state),
            const SizedBox(height: 16.0),

            // ── MAIN VIEW ──
            if (state.filteredFiles.isEmpty)
              VyseraEmptyState(
                icon: Icons.folder_open_outlined,
                title: 'No Files Found',
                description: 'No files match your search or filters in "${activeSpace?.name ?? 'All Spaces'}".',
                ctaLabel: 'Upload First File',
                onCtaPressed: () => showFileFormDialog(context, ref),
              )
            else if (state.viewMode == 'list' && isMobile)
              _buildListView(context, ref, state)
            else
              _buildGridView(context, ref, state),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    FilesState state,
    String? spaceName,
    String? spaceIcon,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📁 Files & Assets Manager', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 4.0),
            Text(
              spaceName != null ? 'Filtered by Space: $spaceIcon $spaceName' : 'All Workspace Files',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        Row(
          children: [
            VyseraButton(
              label: state.viewMode == 'grid' ? 'List View' : 'Grid View',
              icon: state.viewMode == 'grid' ? Icons.format_list_bulleted : Icons.grid_view,
              variant: VyseraButtonVariant.outline,
              onPressed: () {
                ref.read(filesNotifierProvider.notifier).setViewMode(
                      state.viewMode == 'grid' ? 'list' : 'grid',
                    );
              },
            ),
            const SizedBox(width: 8.0),
            VyseraButton(
              label: 'Upload File',
              icon: Icons.upload_file,
              onPressed: () => showFileFormDialog(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, WidgetRef ref, FilesState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search + sort
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 640;

            final searchField = VyseraSearchField(
              placeholder: 'Search files by name or tag...',
              onChanged: (val) => ref.read(filesNotifierProvider.notifier).setSearchQuery(val),
            );
            final sortDropdown = VyseraDropdown<String>(
              label: 'Sort',
              value: state.sortBy,
              items: const [
                DropdownMenuItem(value: FileSortBy.newest, child: Text('Newest')),
                DropdownMenuItem(value: FileSortBy.oldest, child: Text('Oldest')),
                DropdownMenuItem(value: FileSortBy.nameAsc, child: Text('Name A→Z')),
                DropdownMenuItem(value: FileSortBy.nameDesc, child: Text('Name Z→A')),
                DropdownMenuItem(value: FileSortBy.largest, child: Text('Largest')),
                DropdownMenuItem(value: FileSortBy.smallest, child: Text('Smallest')),
              ],
              onChanged: (val) {
                if (val != null) ref.read(filesNotifierProvider.notifier).setSortBy(val);
              },
            );

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  searchField,
                  const SizedBox(height: 12.0),
                  sortDropdown,
                ],
              );
            }

            return Row(
              children: [
                Expanded(flex: 5, child: searchField),
                const SizedBox(width: 12.0),
                Expanded(flex: 2, child: sortDropdown),
              ],
            );
          },
        ),
        const SizedBox(height: 12.0),

        // Category chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _categoryChip(context, ref, state, FileCategory.all, 'All Files'),
              const SizedBox(width: 6.0),
              _categoryChip(context, ref, state, FileCategory.images, '🖼️ Images'),
              const SizedBox(width: 6.0),
              _categoryChip(context, ref, state, FileCategory.documents, '📄 Documents'),
              const SizedBox(width: 6.0),
              _categoryChip(context, ref, state, FileCategory.archives, '📦 Archives'),
              const SizedBox(width: 6.0),
              _categoryChip(context, ref, state, FileCategory.others, '📎 Others'),
            ],
          ),
        ),
        const SizedBox(height: 8.0),

        // Type filter + tag filter chips
        if (state.allTags.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text('Tags: ', style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold)),
                const SizedBox(width: 6.0),
                _tagChip(context, ref, state, null, 'All Tags'),
                for (final tag in state.allTags.take(8)) ...[
                  const SizedBox(width: 6.0),
                  _tagChip(context, ref, state, tag, '#$tag'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8.0),
        ],
      ],
    );
  }

  Widget _categoryChip(BuildContext context, WidgetRef ref, FilesState state, String category, String label) {
    return VyseraChip(
      label: label,
      isSelected: state.selectedCategory == category,
      onTap: () => ref.read(filesNotifierProvider.notifier).setSelectedCategory(category),
    );
  }

  Widget _tagChip(BuildContext context, WidgetRef ref, FilesState state, String? tag, String label) {
    return VyseraChip(
      label: label,
      isSelected: state.selectedTag == tag,
      onTap: () => ref.read(filesNotifierProvider.notifier).setSelectedTag(tag),
    );
  }

  Widget _buildActiveFilterChips(BuildContext context, WidgetRef ref, FilesState state) {
    final notifier = ref.read(filesNotifierProvider.notifier);
    return Wrap(
      spacing: 6.0,
      runSpacing: 6.0,
      children: [
        if (state.selectedTag != null)
          VyseraTag(
            label: state.selectedTag!,
            onRemove: () => notifier.setSelectedTag(null),
          ),
        if (state.selectedFileType != null)
          VyseraTag(
            label: state.selectedFileType!,
            onRemove: () => notifier.setSelectedFileType(null),
          ),
      ],
    );
  }

  Widget _buildGridView(BuildContext context, WidgetRef ref, FilesState state) {
    return BentoGridLayout(
      children: state.filteredFiles.map((file) => _buildFileCard(context, ref, file)).toList(),
    );
  }

  Widget _buildListView(BuildContext context, WidgetRef ref, FilesState state) {
    return Column(
      children: [
        for (final file in state.filteredFiles)
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _buildFileCard(context, ref, file, isList: true),
          ),
      ],
    );
  }

  Widget _buildFileCard(BuildContext context, WidgetRef ref, FileEntity file, {bool isList = false}) {
    final notifier = ref.read(filesNotifierProvider.notifier);
    final color = FilePreviewEngine.fileColor(file);

    final card = VyseraCard(
      isBento: false,
      onTap: () {
        notifier.selectFile(file.id);
        context.go('/file-detail?id=${file.id}');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Icon(FilePreviewEngine.fileIcon(file), size: 26.0, color: color),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      '${FilePreviewEngine.previewLabel(file)} • ${FilePreviewEngine.formatBytes(file.sizeBytes)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              VyseraBadge(label: '.${file.extension.toUpperCase()}', variant: VyseraBadgeVariant.primary),
            ],
          ),
          if (file.tags.isNotEmpty) ...[
            const SizedBox(height: 10.0),
            Wrap(
              spacing: 4.0,
              children: file.tags.take(4).map((t) => VyseraTag(label: t)).toList(),
            ),
          ],
          if (isList) ...[
            const SizedBox(height: 12.0),
            FilePreviewWidget(file: file, height: 120.0),
          ],
          const SizedBox(height: 12.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              VyseraButton(
                label: 'Details',
                variant: VyseraButtonVariant.ghost,
                size: VyseraButtonSize.sm,
                icon: Icons.visibility_outlined,
                onPressed: () {
                  notifier.selectFile(file.id);
                  context.go('/file-detail?id=${file.id}');
                },
              ),
              VyseraIconButton(
                icon: Icons.delete_outline,
                size: 18.0,
                onPressed: () {
                  VyseraDeleteDialog.show(
                    context,
                    itemName: file.name,
                    onDelete: () async {
                      final ok = await notifier.deleteFile(file.id);
                      if (context.mounted && ok) {
                        VyseraToastService.show(context, message: 'File deleted', type: VyseraToastType.info);
                        await notifier.logFileActivity(
                          title: 'File deleted: ${file.name}',
                          description: 'Removed asset .${file.extension}',
                          type: ActivityType.delete,
                          spaceId: file.spaceId,
                        );
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );

    return card;
  }
}
