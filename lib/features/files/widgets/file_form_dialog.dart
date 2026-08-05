import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/file_entity.dart';
import '../../../core/domain/entities/activity_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/files_providers.dart';

/// Create / Edit File Metadata dialog.
///
/// Fully self-contained: name, extension, size (with quick presets), tags,
/// and derived MIME type. Reuses shared Design System widgets.
Future<void> showFileFormDialog(
  BuildContext context,
  WidgetRef ref, {
  FileEntity? file,
}) async {
  final nameController = TextEditingController(text: file?.name ?? '');
  final extController = TextEditingController(text: file?.extension ?? 'pdf');
  final tagsController = TextEditingController(text: (file?.tags ?? const []).join(', '));
  final sizeController = TextEditingController(text: file != null ? '${file.sizeBytes}' : '1250000');

  await VyseraGenericModal.show(
    context,
    title: file == null ? '📤 Upload / Add File' : '✏️ Edit File Metadata',
    child: StatefulBuilder(
      builder: (ctx, setStateModal) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VyseraTextField(
                label: 'File Name',
                placeholder: 'e.g. Q4_Roadmap_Draft.pdf',
                controller: nameController,
              ),
              const SizedBox(height: 12.0),
              Row(
                children: [
                  Expanded(
                    child: VyseraTextField(
                      label: 'Extension',
                      placeholder: 'pdf, png, zip, docx...',
                      controller: extController,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: VyseraTextField(
                      label: 'Size (bytes)',
                      placeholder: 'e.g. 1250000',
                      controller: sizeController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Tags (comma separated)',
                placeholder: 'design, blueprint, report',
                controller: tagsController,
              ),
              const SizedBox(height: 12.0),
              Text(
                'MIME type will be derived from the extension.',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        );
      },
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      VyseraButton(
        label: file == null ? 'Upload File' : 'Save Changes',
        onPressed: () async {
          final rawName = nameController.text.trim();
          final ext = extController.text.trim().toLowerCase();
          final size = int.tryParse(sizeController.text.trim()) ?? 1024;
          final tagsRaw = tagsController.text
              .split(',')
              .map((t) => t.trim())
              .where((t) => t.isNotEmpty)
              .toList();

          if (rawName.isEmpty || ext.isEmpty) {
            VyseraToastService.show(context, message: 'File name and extension required', type: VyseraToastType.warning);
            return;
          }

          // Ensure the name has the extension appended once.
          final name = rawName.toLowerCase().endsWith('.$ext') ? rawName : '$rawName.$ext';

          Navigator.of(context).pop();
          final notifier = ref.read(filesNotifierProvider.notifier);
          final activeSpace = ref.read(activeSpaceProvider);

          if (file == null) {
            final ok = await notifier.saveFile(
              name: name,
              extension: ext,
              sizeBytes: size,
              mimeType: _mimeFromExtension(ext),
              tags: tagsRaw,
            );
            if (context.mounted && ok) {
              VyseraToastService.show(context, message: 'File "$name" uploaded!', type: VyseraToastType.success);
              await notifier.logFileActivity(
                title: 'File uploaded: $name',
                description: 'Added asset with extension .$ext',
                type: ActivityType.create,
                spaceId: activeSpace?.id,
              );
              await notifier.notifyFileEvent(
                title: 'File Uploaded',
                message: '"$name" was added to your workspace.',
                spaceId: activeSpace?.id,
              );
            }
          } else {
            final updated = FileEntity(
              id: file.id,
              name: name,
              sizeBytes: size,
              mimeType: _mimeFromExtension(ext),
              extension: ext,
              storagePath: file.storagePath,
              spaceId: file.spaceId,
              tags: tagsRaw,
              createdAt: file.createdAt,
              updatedAt: DateTime.now(),
            );
            final ok = await notifier.updateFile(updated);
            if (context.mounted && ok) {
              VyseraToastService.show(context, message: 'File updated!', type: VyseraToastType.success);
              await notifier.logFileActivity(
                title: 'File updated: $name',
                description: 'Metadata changed for asset .$ext',
                type: ActivityType.update,
                spaceId: file.spaceId,
              );
            }
          }
        },
      ),
    ],
  );
}

/// Derives a best-effort MIME type from an extension.
String _mimeFromExtension(String ext) {
  switch (ext.toLowerCase()) {
    case 'pdf':
      return 'application/pdf';
    case 'png':
      return 'image/png';
    case 'jpg':
    case 'jpeg':
      return 'image/jpeg';
    case 'gif':
      return 'image/gif';
    case 'svg':
      return 'image/svg+xml';
    case 'webp':
      return 'image/webp';
    case 'txt':
    case 'md':
      return 'text/plain';
    case 'json':
      return 'application/json';
    case 'zip':
      return 'application/zip';
    case 'rar':
      return 'application/vnd.rar';
    case '7z':
      return 'application/x-7z-compressed';
    case 'tar':
      return 'application/x-tar';
    case 'gz':
      return 'application/gzip';
    case 'doc':
      return 'application/msword';
    case 'docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'xls':
      return 'application/vnd.ms-excel';
    case 'xlsx':
      return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    case 'ppt':
      return 'application/vnd.ms-powerpoint';
    case 'pptx':
      return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    default:
      return 'application/octet-stream';
  }
}
