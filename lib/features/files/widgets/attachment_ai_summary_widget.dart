import 'package:flutter/material.dart';

class AttachmentAISummaryWidget extends StatelessWidget {
  final String summaryText;
  final bool isLoading;

  const AttachmentAISummaryWidget({
    super.key,
    this.summaryText = '• Document outlines key architectural decisions.\n• Standardized clean architecture with Riverpod state management.\n• Offline-first AES-256 local database persistence.',
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: theme.colorScheme.primary,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  'AI Document Insights',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (isLoading)
              const LinearProgressIndicator()
            else
              Text(
                summaryText,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.4,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
