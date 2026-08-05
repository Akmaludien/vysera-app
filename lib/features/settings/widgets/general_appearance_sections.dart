import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/shared.dart';

import '../providers/settings_providers.dart';
import 'accent_color_picker_grid.dart';
import 'language_selector_tile.dart';
import 'settings_tile.dart';
import 'theme_settings_selector.dart';

class GeneralSettingsSection extends ConsumerWidget {
  const GeneralSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsNotifierProvider);
    final notifier = ref.read(settingsNotifierProvider.notifier);
    return VyseraSectionCard(
      title: 'General',
      subtitle: 'Bahasa, regional, notification, dan behaviour umum',
      child: Column(
        children: [
          LanguageSelectorTile(
            settings: state.configuration.language,
            onLanguageChanged: notifier.updateLanguageConfiguration,
            onDateFormatChanged: notifier.updateDateFormat,
          ),
          SettingsSwitchTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Aktifkan reminder dan notification lokal.',
            value: state.settings.notificationsEnabled,
            onChanged: notifier.toggleNotifications,
          ),
          const VyseraDivider(),
          SettingsSwitchTile(
            icon: Icons.volume_up_outlined,
            title: 'Notification sounds',
            value: state.settings.soundEnabled,
            onChanged: notifier.toggleSound,
          ),
          const VyseraDivider(),
          SettingsSwitchTile(
            icon: Icons.auto_awesome_outlined,
            title: 'AI proactive suggestions',
            subtitle: 'Preference UI; tidak mengubah AI Runtime.',
            value: state.settings.aiAutoSuggestions,
            onChanged: notifier.toggleAiAutoSuggestions,
          ),
        ],
      ),
    );
  }
}

class AppearanceSettingsSection extends ConsumerWidget {
  const AppearanceSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(settingsNotifierProvider).configuration;
    final notifier = ref.read(settingsNotifierProvider.notifier);
    return VyseraSectionCard(
      title: 'Appearance',
      subtitle: 'Material 3 theme dan visual preferences',
      child: Column(
        children: [
          ThemeSettingsSelector(
            settings: config.theme,
            onThemeModeChanged: notifier.updateThemeMode,
            onAnimationsToggled: notifier.toggleAnimations,
            onHighContrastToggled: notifier.toggleHighContrast,
          ),
          AccentColorPickerGrid(
            settings: config.accentColor,
            onPresetSelected: notifier.updateAccentColor,
          ),
          SettingsSwitchTile(
            icon: Icons.density_small_outlined,
            title: 'Compact density',
            subtitle: 'Kurangi spacing pada daftar dan panel.',
            value: config.compactDensity,
            onChanged: notifier.toggleCompactDensity,
          ),
        ],
      ),
    );
  }
}
