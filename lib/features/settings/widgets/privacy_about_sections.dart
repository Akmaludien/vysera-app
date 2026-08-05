import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/shared.dart';
import '../providers/settings_providers.dart';
import 'settings_tile.dart';

class PrivacySettingsSection extends ConsumerWidget {
  const PrivacySettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(settingsNotifierProvider).configuration;
    final notifier = ref.read(settingsNotifierProvider.notifier);
    return VyseraSectionCard(
      title: 'Privacy',
      subtitle: 'Kontrol data lokal dan telemetry',
      child: Column(
        children: [
          SettingsSwitchTile(
            icon: Icons.history_outlined,
            title: 'Local activity history',
            subtitle: 'Simpan histori aktivitas hanya pada perangkat ini.',
            value: config.localHistoryEnabled,
            onChanged: notifier.toggleLocalHistory,
          ),
          const VyseraDivider(),
          SettingsSwitchTile(
            icon: Icons.analytics_outlined,
            title: 'Anonymous analytics',
            subtitle: 'Nonaktif secara default.',
            value: config.analyticsEnabled,
            onChanged: notifier.toggleAnalytics,
          ),
          const VyseraDivider(),
          SettingsSwitchTile(
            icon: Icons.bug_report_outlined,
            title: 'Crash reports',
            subtitle: 'Nonaktif secara default dan tidak mengirim API key.',
            value: config.crashReportsEnabled,
            onChanged: notifier.toggleCrashReports,
          ),
        ],
      ),
    );
  }
}

class AboutSettingsSection extends StatelessWidget {
  const AboutSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const VyseraSectionCard(
      title: 'About',
      subtitle: 'Vysera Personal AI Workspace',
      child: Column(
        children: [
          SettingsTile(
            icon: Icons.info_outline,
            title: 'Version 1.0.0+1',
            subtitle: 'Flutter Material 3 · Offline-first · Clean Architecture',
          ),
          VyseraDivider(),
          SettingsTile(
            icon: Icons.verified_user_outlined,
            title: 'Local ownership',
            subtitle:
                'Personal workspace, bukan SaaS. Data tetap dimiliki pengguna.',
          ),
        ],
      ),
    );
  }
}
