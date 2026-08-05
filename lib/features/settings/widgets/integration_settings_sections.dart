import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/plugins/models/plugin_manifest.dart';
import '../../../core/plugins/models/plugin_metadata.dart';
import '../../../core/plugins/providers/plugin_runtime_providers.dart';
import '../../../shared/shared.dart';

import '../providers/settings_providers.dart';
import 'ai_provider_settings_dialog.dart';
import 'settings_tile.dart';

class AiProviderSettingsSection extends ConsumerWidget {
  const AiProviderSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(settingsNotifierProvider).configuration.aiProvider;
    return VyseraSectionCard(
      title: 'AI Provider Settings',
      subtitle: 'BYO API Key dan Base URL — configuration only',
      child: SettingsTile(
        icon: Icons.key_outlined,
        title: config.provider.label,
        subtitle: '${config.baseUrl}\nAPI Key: ${config.maskedApiKey}',
        trailing: const Icon(Icons.edit_outlined),
        onTap: () async {
          final updated = await AiProviderSettingsDialog.show(
            context,
            initialValue: config,
          );
          if (updated != null) {
            ref
                .read(settingsNotifierProvider.notifier)
                .updateAiProvider(updated);
          }
        },
      ),
    );
  }
}

class PluginSettingsSection extends ConsumerWidget {
  const PluginSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manifests = ref.watch(runtimePluginsProvider);
    final metadata = ref.watch(runtimePluginMetadataProvider);
    final autoUpdates =
        ref.watch(settingsNotifierProvider).configuration.pluginAutoUpdates;
    return VyseraSectionCard(
      title: 'Plugin Settings',
      subtitle: 'Kelola plugin melalui Plugin Runtime yang sudah tersedia',
      child: Column(
        children: [
          SettingsSwitchTile(
            icon: Icons.system_update_alt_outlined,
            title: 'Automatic plugin updates',
            subtitle: 'Default off untuk menjaga kontrol lokal.',
            value: autoUpdates,
            onChanged: ref
                .read(settingsNotifierProvider.notifier)
                .togglePluginAutoUpdates,
          ),
          const VyseraDivider(),
          if (manifests.isEmpty)
            const SettingsTile(
              icon: Icons.extension_off_outlined,
              title: 'Belum ada plugin terpasang',
              subtitle: 'Plugin Runtime siap, tetapi registry masih kosong.',
            )
          else
            ...manifests.map((manifest) => _PluginTile(
                  manifest: manifest,
                  metadata: _metadataFor(metadata, manifest.id),
                )),
        ],
      ),
    );
  }

  PluginMetadata? _metadataFor(List<PluginMetadata> metadata, String id) {
    for (final item in metadata) {
      if (item.pluginId == id) return item;
    }
    return null;
  }
}

class _PluginTile extends ConsumerWidget {
  final PluginManifest manifest;
  final PluginMetadata? metadata;

  const _PluginTile({required this.manifest, required this.metadata});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = metadata?.enabled ?? false;
    return SettingsSwitchTile(
      icon: Icons.extension_outlined,
      title: '${manifest.name} · v${manifest.version}',
      subtitle: manifest.description,
      value: enabled,
      onChanged: (value) async {
        try {
          if (value) {
            await ref.read(enablePluginUseCaseProvider).execute(manifest.id);
          } else {
            await ref.read(disablePluginUseCaseProvider).execute(manifest.id);
          }
        } catch (error) {
          if (context.mounted) {
            VyseraSnackbarService.show(context,
                message: 'Plugin gagal diperbarui: $error');
          }
        }
      },
    );
  }
}
