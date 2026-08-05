import 'package:flutter/material.dart';
import '../models/accent_color_settings_model.dart';

/// Standalone UI Widget Component for selecting Accent Color Preset
class AccentColorPickerGrid extends StatelessWidget {
  final AccentColorSettingsModel settings;
  final ValueChanged<VyseraAccentColorPreset> onPresetSelected;

  const AccentColorPickerGrid({
    super.key,
    required this.settings,
    required this.onPresetSelected,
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
                Icon(Icons.color_lens_outlined,
                    color: theme.colorScheme.primary),
                Text('Warna Aksen Personal (Accent Color)',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Pilih tema warna utama untuk pengalaman visual workspace:',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: VyseraAccentColorPreset.values.map((preset) {
                final isSelected = settings.selectedPreset == preset;
                return InkWell(
                  onTap: () => onPresetSelected(preset),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 100,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                      color: isSelected
                          ? theme.colorScheme.primaryContainer
                              .withValues(alpha: 0.3)
                          : theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.3),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: preset.primaryColor,
                          child: isSelected
                              ? const Icon(Icons.check,
                                  size: 20, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          preset.label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
