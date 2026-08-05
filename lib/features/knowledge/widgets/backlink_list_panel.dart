import 'package:flutter/material.dart';

class BacklinkListPanel extends StatelessWidget {
  final String currentNoteTitle;
  final List<String> incomingLinks;
  final List<String> outgoingLinks;
  final ValueChanged<String>? onNoteTap;

  const BacklinkListPanel({
    super.key,
    required this.currentNoteTitle,
    this.incomingLinks = const ['System Architecture Spec', 'Riverpod State Plan'],
    this.outgoingLinks = const ['Offline Database Encryption', 'AI Subagent Coordinator'],
    this.onNoteTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.link_rounded, color: theme.colorScheme.primary, size: 18),
                const SizedBox(width: 6),
                Text(
                  'Knowledge Links for "$currentNoteTitle"',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Linked References (Backlinks):',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: incomingLinks.map((link) {
                return ActionChip(
                  avatar: const Icon(Icons.arrow_back_rounded, size: 12),
                  label: Text(link),
                  onPressed: () => onNoteTap?.call(link),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
