import 'package:flutter/material.dart';
import '../models/backup_restore_manifest_model.dart';

/// Standalone UI Widget Component for Local Backup & Restore Management
class BackupRestoreCard extends StatelessWidget {
  final BackupRestoreManifestModel? lastBackupManifest;
  final VoidCallback onCreateBackup;
  final VoidCallback onRestoreBackup;
  final bool isProcessing;

  const BackupRestoreCard({
    super.key,
    this.lastBackupManifest,
    required this.onCreateBackup,
    required this.onRestoreBackup,
    this.isProcessing = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.backup_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Cadangan Lokal & Pemulihan (Local Backup)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.lock_outline, size: 14),
                  label: const Text('AES-256 Encrypted'),
                  labelStyle: const TextStyle(
                      fontSize: 10, fontWeight: FontWeight.bold),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Seluruh data disimpan secara lokal pada perangkat pribadi Anda (Offline-First, Local Ownership):',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (lastBackupManifest != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cadangan Terakhir:',
                          style: theme.textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          lastBackupManifest!.formattedSize,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Waktu: ${lastBackupManifest!.createdAt.toString().split('.')[0]}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      'Cakup: ${lastBackupManifest!.scope.label}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing ? null : onCreateBackup,
                    icon: const Icon(Icons.save_alt),
                    label: const Text('Buat Cadangan'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isProcessing ? null : onRestoreBackup,
                    icon: const Icon(Icons.settings_backup_restore),
                    label: const Text('Pulihkan Data'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
