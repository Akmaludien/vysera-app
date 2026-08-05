import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/shared.dart';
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

class BackupRestoreSettingsSection extends StatelessWidget {
  const BackupRestoreSettingsSection({super.key});

  void _showPlaceholder(BuildContext context, String action) {
    VyseraGenericModal.show(
      context,
      title: '$action workspace',
      child: const Text(
        'Integration placeholder. File picker, encryption, dan workspace archive akan dihubungkan pada work package integrasi berikutnya.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return VyseraSectionCard(
      title: 'Backup & Restore',
      subtitle: 'Placeholder integration untuk local workspace archive',
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          VyseraButton(
            label: 'Create backup',
            icon: Icons.download_outlined,
            variant: VyseraButtonVariant.outline,
            onPressed: () => _showPlaceholder(context, 'Backup'),
          ),
          VyseraButton(
            label: 'Restore backup',
            icon: Icons.upload_outlined,
            variant: VyseraButtonVariant.outline,
            onPressed: () => _showPlaceholder(context, 'Restore'),
          ),
        ],
      ),
    );
  }
}
