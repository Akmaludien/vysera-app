import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/shared.dart';
import '../providers/settings_providers.dart';
import '../widgets/data_backup_sections.dart';
import '../widgets/general_appearance_sections.dart';
import '../widgets/integration_settings_sections.dart';
import '../widgets/privacy_about_sections.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsNotifierProvider);

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SettingsHeader(isLoading: state.isLoading),
            if (state.error != null) ...[
              const SizedBox(height: 16),
              VyseraErrorState(
                title: 'Settings tidak dapat dimuat',
                message: state.error!,
                onRetry:
                    ref.read(settingsNotifierProvider.notifier).loadSettings,
              ),
            ] else ...[
              const SizedBox(height: 24),
              const _ResponsiveSettingsContent(),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  final bool isLoading;

  const _SettingsHeader({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Settings', style: theme.textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text(
                'Kelola workspace, appearance, provider configuration, plugin, privacy, dan data lokal.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (isLoading)
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }
}

class _ResponsiveSettingsContent extends StatelessWidget {
  const _ResponsiveSettingsContent();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < Breakpoints.mobileMax) {
          return const Column(
            children: [
              GeneralSettingsSection(),
              _Gap(),
              AppearanceSettingsSection(),
              _Gap(),
              AiProviderSettingsSection(),
              _Gap(),
              PluginSettingsSection(),
              _Gap(),
              DataStorageSettingsSection(),
              _Gap(),
              PrivacySettingsSection(),
              _Gap(),
              BackupRestoreSettingsSection(),
              _Gap(),
              AboutSettingsSection(),
            ],
          );
        }

        return const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  GeneralSettingsSection(),
                  _Gap(),
                  AppearanceSettingsSection(),
                  _Gap(),
                  DataStorageSettingsSection(),
                  _Gap(),
                  AboutSettingsSection(),
                ],
              ),
            ),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  AiProviderSettingsSection(),
                  _Gap(),
                  PluginSettingsSection(),
                  _Gap(),
                  PrivacySettingsSection(),
                  _Gap(),
                  BackupRestoreSettingsSection(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) => const SizedBox(height: 20);
}
