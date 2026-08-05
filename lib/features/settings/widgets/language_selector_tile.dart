import 'package:flutter/material.dart';
import '../models/language_settings_model.dart';

/// Standalone UI Widget Component for Language and Localization Selection
class LanguageSelectorTile extends StatelessWidget {
  final LanguageSettingsModel settings;
  final ValueChanged<VyseraLanguage> onLanguageChanged;
  final ValueChanged<VyseraDateFormat>? onDateFormatChanged;

  const LanguageSelectorTile({
    super.key,
    required this.settings,
    required this.onLanguageChanged,
    this.onDateFormatChanged,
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
                Icon(Icons.language_outlined, color: theme.colorScheme.primary),
                Text('Bahasa & Regional (Localization)',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Bahasa Antarmuka (Interface Language)'),
                const SizedBox(height: 6),
                DropdownButtonFormField<VyseraLanguage>(
                  initialValue: settings.language,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (VyseraLanguage? newValue) {
                    if (newValue != null) {
                      onLanguageChanged(newValue);
                    }
                  },
                  items: VyseraLanguage.values.map((VyseraLanguage lang) {
                    return DropdownMenuItem<VyseraLanguage>(
                      value: lang,
                      child: Text('${lang.flagEmoji} ${lang.label}'),
                    );
                  }).toList(),
                ),
              ],
            ),
            if (onDateFormatChanged != null) ...[
              const Divider(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Format Tanggal (Date Format)'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<VyseraDateFormat>(
                    initialValue: settings.dateFormat,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (VyseraDateFormat? newFormat) {
                      if (newFormat != null) {
                        onDateFormatChanged!(newFormat);
                      }
                    },
                    items:
                        VyseraDateFormat.values.map((VyseraDateFormat format) {
                      return DropdownMenuItem<VyseraDateFormat>(
                        value: format,
                        child: Text(
                          format.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
