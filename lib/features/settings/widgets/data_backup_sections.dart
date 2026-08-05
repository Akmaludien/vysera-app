import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/backup/local_backup_restore_service.dart';
import '../../../shared/shared.dart';
import '../models/backup_restore_manifest_model.dart';
import '../providers/settings_providers.dart';
import 'settings_tile.dart';

class DataStorageSettingsSection extends ConsumerWidget {
  const DataStorageSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsNotifierProvider);
    final notifier = ref.read(settingsNotifierProvider.notifier);
    return VyseraSectionCard(
      title: 'Data & Storage',
      subtitle: 'Offline storage dan autosave workspace',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SettingsTile(
            icon: Icons.storage_outlined,
            title: 'Local database',
            subtitle: 'Isar · data tersimpan pada perangkat pengguna.',
          ),
          const VyseraDivider(),
          VyseraDropdown<int>(
            label: 'Autosave interval',
            value: state.settings.autoSaveInterval,
            items: const [
              DropdownMenuItem(value: 5, child: Text('5 seconds')),
              DropdownMenuItem(value: 15, child: Text('15 seconds')),
              DropdownMenuItem(value: 30, child: Text('30 seconds')),
              DropdownMenuItem(value: 60, child: Text('60 seconds')),
            ],
            onChanged: (value) {
              if (value != null) notifier.updateAutoSaveInterval(value);
            },
          ),
          const SizedBox(height: 16),
          VyseraButton(
            label: 'Reset settings',
            icon: Icons.restore,
            variant: VyseraButtonVariant.danger,
            onPressed: () => VyseraConfirmDialog.show(
              context,
              title: 'Reset settings?',
              message:
                  'Semua preference Settings akan dikembalikan ke default. Data workspace tidak dihapus.',
              confirmLabel: 'Reset',
              cancelLabel: 'Batal',
              onConfirm: () async {
                final success = await notifier.resetToFactoryDefaults();
                if (context.mounted) {
                  VyseraSnackbarService.show(
                    context,
                    message: success
                        ? 'Settings berhasil direset.'
                        : 'Settings gagal direset.',
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class BackupRestoreSettingsSection extends ConsumerStatefulWidget {
  const BackupRestoreSettingsSection({super.key});

  @override
  ConsumerState<BackupRestoreSettingsSection> createState() =>
      _BackupRestoreSettingsSectionState();
}

class _BackupRestoreSettingsSectionState
    extends ConsumerState<BackupRestoreSettingsSection> {
  final LocalBackupRestoreService _backupService =
      LocalBackupRestoreService();
  List<BackupRestoreManifestModel> _backups = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBackups();
  }

  Future<void> _loadBackups() async {
    final backups = await _backupService.listBackups();
    if (mounted) {
      setState(() => _backups = backups);
    }
  }

  Future<void> _createBackup(BackupScope scope) async {
    setState(() => _isLoading = true);
    try {
      final manifest = await _backupService.createBackup(scope: scope);
      await _loadBackups();
      if (mounted) {
        VyseraToastService.show(
          context,
          message:
              '✅ Backup created! (${manifest.formattedSize}, ${manifest.totalItems} items)',
          type: VyseraToastType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        VyseraToastService.show(
          context,
          message: '❌ Backup failed: $e',
          type: VyseraToastType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _restoreBackup(String backupId) async {
    VyseraConfirmDialog.show(
      context,
      title: 'Restore workspace?',
      message:
          'Data workspace saat ini akan diganti dengan data dari backup. Pastikan backup terbaru sudah dibuat sebelum melanjutkan.',
      confirmLabel: 'Restore',
      cancelLabel: 'Batal',
      onConfirm: () async {
        setState(() => _isLoading = true);
        try {
          final data = await _backupService.restoreBackup(backupId);
          if (mounted) {
            if (data != null) {
              VyseraToastService.show(
                context,
                message:
                    '✅ Workspace restored! (${data['itemCount'] ?? 0} items)',
                type: VyseraToastType.success,
              );
            } else {
              VyseraToastService.show(
                context,
                message: '❌ Restore failed: backup corrupt or missing.',
                type: VyseraToastType.error,
              );
            }
          }
        } finally {
          if (mounted) setState(() => _isLoading = false);
        }
      },
    );
  }

  Future<void> _deleteBackup(String backupId) async {
    VyseraDeleteDialog.show(
      context,
      itemName: backupId,
      onDelete: () async {
        final deleted = await _backupService.deleteBackup(backupId);
        await _loadBackups();
        if (mounted) {
          VyseraToastService.show(
            context,
            message: deleted
                ? 'Backup deleted.'
                : 'Backup not found.',
            type: VyseraToastType.info,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return VyseraSectionCard(
      title: 'Backup & Restore',
      subtitle: _backups.isEmpty
          ? 'Belum ada backup. Buat backup pertama Anda.'
          : '${_backups.length} backup tersedia · Terakhir: ${_formatDate(_backups.first.createdAt)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Action Buttons
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              VyseraButton(
                label: _isLoading ? 'Processing...' : 'Create backup',
                icon: _isLoading ? Icons.hourglass_top : Icons.download_outlined,
                variant: VyseraButtonVariant.outline,
                onPressed: _isLoading
                    ? null
                    : () => _createBackup(BackupScope.fullWorkspace),
              ),
              VyseraButton(
                label: 'Restore latest',
                icon: Icons.upload_outlined,
                variant: VyseraButtonVariant.outline,
                onPressed: (_isLoading || _backups.isEmpty)
                    ? null
                    : () => _restoreBackup(_backups.first.backupId),
              ),
            ],
          ),

          // Backup History
          if (_backups.isNotEmpty) ...[
            const SizedBox(height: 16),
            const VyseraDivider(),
            const SizedBox(height: 12),
            Text(
              'Backup history',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _backups.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final backup = _backups[index];
                return ListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: colorScheme.outlineVariant.withAlpha(80),
                    ),
                  ),
                  leading: Icon(
                    backup.isEncrypted
                        ? Icons.lock_outline
                        : Icons.lock_open_outlined,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  title: Text(
                    '${backup.scope.label} · ${backup.formattedSize}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  subtitle: Text(
                    '${_formatDate(backup.createdAt)} · ${backup.totalItems} items · v${backup.appVersion}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.restore, size: 18),
                        tooltip: 'Restore backup ini',
                        onPressed: () => _restoreBackup(backup.backupId),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline,
                            size: 18, color: colorScheme.error),
                        tooltip: 'Hapus backup',
                        onPressed: () => _deleteBackup(backup.backupId),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
}
