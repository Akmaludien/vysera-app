import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/activity_entity.dart';
import '../engine/file_preview_engine.dart';
import '../providers/files_providers.dart';
import '../widgets/file_form_dialog.dart';
import '../widgets/file_preview_widget.dart';

/// File Detail Screen — full metadata view with type-based preview,
/// edit/delete, size info, extension badge, tags, and activity/notification
/// integration.
class FileDetailScreen extends ConsumerWidget {
  final String? fileId;

  const FileDetailScreen({
    super.key,
    this.fileId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(filesNotifierProvider);
    final file = state.fileById(fileId) ?? state.fileById(state.selectedFileId);
    final notifier = ref.read(filesNotifierProvider.notifier);

    if (file == null) {
      return SingleChildScrollView(
        child: AdaptivePadding(
          child: VyseraEmptyState(
            icon: Icons.folder_off_outlined,
            title: 'File Not Found',
            description: 'The file you are looking for does not exist.',
            ctaLabel: 'Back to Files',
            onCtaPressed: () => context.go('/files'),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Back bar ──
            Row(
              children: [
                VyseraIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back to Files',
                  onPressed: () => context.go('/files'),
                ),
                const SizedBox(width: 8.0),
                Text('File Detail', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                VyseraButton(
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  variant: VyseraButtonVariant.outline,
                  size: VyseraButtonSize.sm,
                  onPressed: () => showFileFormDialog(context, ref, file: file),
                ),
                const SizedBox(width: 8.0),
                VyseraButton(
                  label: 'Delete',
                  icon: Icons.delete_outline,
                  variant: VyseraButtonVariant.danger,
                  size: VyseraButtonSize.sm,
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
                          if (context.mounted) context.go('/files');
                        }
                      },
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20.0),

            // ── Title + extension badge ──
            Row(
              children: [
                Expanded(
                  child: Text(
                    file.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12.0),
                VyseraBadge(label: '.${file.extension.toUpperCase()}', variant: VyseraBadgeVariant.primary),
              ],
            ),
            const SizedBox(height: 8.0),

            // ── Preview ──
            FilePreviewWidget(file: file, height: 180.0),
            const SizedBox(height: 20.0),

            // ── Metadata card ──
            VyseraSectionCard(
              title: '📋 File Metadata',
              subtitle: 'Storage details for this asset',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metaRow(context, Icons.drive_file_rename_outline, 'File Name', file.name),
                  const VyseraDivider(height: 12.0),
                  _metaRow(context, Icons.data_usage, 'Size', FilePreviewEngine.formatBytes(file.sizeBytes)),
                  const VyseraDivider(height: 12.0),
                  _metaRow(context, Icons.category_outlined, 'Type', FilePreviewEngine.previewLabel(file)),
                  const VyseraDivider(height: 12.0),
                  _metaRow(context, Icons.label_outline, 'MIME Type', file.mimeType),
                  const VyseraDivider(height: 12.0),
                  _metaRow(context, Icons.folder_outlined, 'Storage Path', file.storagePath),
                  const VyseraDivider(height: 12.0),
                  _metaRow(context, Icons.workspaces_outline, 'Space', file.spaceId ?? 'Global'),
                  const VyseraDivider(height: 12.0),
                  _metaRow(context, Icons.schedule, 'Created', _formatDateTime(file.createdAt)),
                  const VyseraDivider(height: 12.0),
                  _metaRow(context, Icons.update, 'Updated', _formatDateTime(file.updatedAt)),
                  if (file.tags.isNotEmpty) ...[
                    const VyseraDivider(height: 12.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2.0),
                          child: Icon(Icons.sell_outlined, size: 18.0, color: Colors.grey),
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: Wrap(
                            spacing: 6.0,
                            runSpacing: 6.0,
                            children: file.tags.map((t) => VyseraTag(label: t)).toList(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // ── Action buttons ──
            Row(
              children: [
                Expanded(
                  child: VyseraButton(
                    label: 'Edit File',
                    icon: Icons.edit_outlined,
                    variant: VyseraButtonVariant.outline,
                    onPressed: () => showFileFormDialog(context, ref, file: file),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: VyseraButton(
                    label: 'Delete File',
                    icon: Icons.delete_outline,
                    variant: VyseraButtonVariant.danger,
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
                            if (context.mounted) context.go('/files');
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18.0, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 8.0),
        SizedBox(
          width: 110.0,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}, ${two(d.hour)}:${two(d.minute)}';
  }
}
