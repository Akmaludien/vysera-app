import 'package:flutter/material.dart';
import '../widgets/byo_key_input_tile.dart';
import '../widgets/plugin_management_tile.dart';
import '../../../core/contracts/ai_provider_adapter_contract.dart';
import '../../../core/plugins/plugin_lifecycle_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    const mockPlugin = PluginMetadata(
      id: 'plg_calc',
      name: 'Math Calculator Plugin',
      version: '1.0.0',
      description: 'Perform advanced mathematical evaluations directly inside notes.',
      status: PluginStatus.active,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Configuration'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: BYO Key Provider Settings
          Text(
            'BYO AI Provider Keys',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          const BYOKeyInputTile(providerType: AIProviderType.openai),
          const BYOKeyInputTile(providerType: AIProviderType.anthropic),
          const BYOKeyInputTile(providerType: AIProviderType.gemini),
          const BYOKeyInputTile(providerType: AIProviderType.ollama),

          const SizedBox(height: 24),

          // Section 2: Sandboxed Local Plugins
          Text(
            'Local Plugins & Extensions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          PluginManagementTile(
            plugin: mockPlugin,
            onToggleEnabled: (val) {},
          ),

          const SizedBox(height: 24),

          // Section 3: Privacy & Local Guarantee Info
          Card(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: Colors.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '100% Local & Private Guarantee',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your data stays on your device. Zero telemetry, zero external tracking.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
