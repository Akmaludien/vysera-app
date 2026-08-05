import 'package:flutter/material.dart';
import '../models/theme_settings_model.dart';

/// Standalone UI Widget Component for selecting Theme Mode
class ThemeSettingsSelector extends StatelessWidget {
  final ThemeSettingsModel settings;
  final ValueChanged<VyseraThemeMode> onThemeModeChanged;
  final ValueChanged<bool>? onAnimationsToggled;
  final ValueChanged<bool>? onHighContrastToggled;

  const ThemeSettingsSelector({
    super.key,
    required this.settings,
    required this.onThemeModeChanged,
    this.onAnimationsToggled,
    this.onHighContrastToggled,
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
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.palette_outlined, color: theme.colorScheme.primary),
                Text('Tema & Tampilan (Theme)',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: VyseraThemeMode.values.map((mode) {
                final isSelected = settings.mode == mode;
                return ChoiceChip(
                  avatar: Icon(
                    mode.icon,
                    size: 18,
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  label: Text(mode.label),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      onThemeModeChanged(mode);
                    }
                  },
                  selectedColor: theme.colorScheme.primary,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
            if (onAnimationsToggled != null) ...[
              const Divider(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title:
                    const Text('Animasi Antarmuka (Smooth Micro-animations)'),
                subtitle:
                    const Text('Mengaktifkan transisi dan animasi responsif'),
                value: settings.enableAnimations,
                onChanged: onAnimationsToggled,
              ),
            ],
            if (onHighContrastToggled != null) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Kontras Tinggi (High Contrast)'),
                subtitle: const Text('Meningkatkan keterbacaan elemen visual'),
                value: settings.highContrast,
                onChanged: onHighContrastToggled,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
