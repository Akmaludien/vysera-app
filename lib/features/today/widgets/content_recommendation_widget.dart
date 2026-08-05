import 'package:flutter/material.dart';

class ContentRecommendationWidget extends StatelessWidget {
  final List<String> recommendedTitles;
  final ValueChanged<String>? onItemTap;

  const ContentRecommendationWidget({
    super.key,
    this.recommendedTitles = const [
      'Sprint 23 Architecture Review',
      'Flutter Material 3 Migration Checklist',
      'AI Prompt Template Collection',
    ],
    this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Smart Recommendations',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: recommendedTitles.map((title) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined, size: 18),
                  title: Text(
                    title,
                    style: theme.textTheme.bodyMedium,
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
                  onTap: () => onItemTap?.call(title),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
