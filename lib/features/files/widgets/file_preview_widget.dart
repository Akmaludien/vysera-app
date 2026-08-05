import 'package:flutter/material.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/file_entity.dart';
import '../engine/file_preview_engine.dart';

/// Type-based placeholder preview for a file.
///
/// For inline-previewable types (image/pdf/text) it renders a placeholder
/// banner with the appropriate icon and a "preview not yet supported" notice.
/// For non-inline types (document/archive/generic) it renders a metadata card.
class FilePreviewWidget extends StatelessWidget {
  final FileEntity file;
  final double height;

  const FilePreviewWidget({
    super.key,
    required this.file,
    this.height = 160.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canInline = FilePreviewEngine.canPreviewInline(file);
    final color = FilePreviewEngine.fileColor(file);
    final emoji = FilePreviewEngine.previewEmoji(file);
    final label = FilePreviewEngine.previewLabel(file);

    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40.0)),
          const SizedBox(height: 8.0),
          Icon(FilePreviewEngine.fileIcon(file), size: 28.0, color: color),
          const SizedBox(height: 6.0),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4.0),
          Text(
            canInline
                ? 'Inline preview placeholder — content preview not yet supported.'
                : 'No inline preview available for this file type.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8.0),
          Wrap(
            spacing: 4.0,
            children: [
              VyseraBadge(label: '.${file.extension.toUpperCase()}', variant: VyseraBadgeVariant.neutral),
              VyseraBadge(label: FilePreviewEngine.formatBytes(file.sizeBytes), variant: VyseraBadgeVariant.primary),
            ],
          ),
        ],
      ),
    );
  }
}
