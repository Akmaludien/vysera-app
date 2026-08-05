import 'package:flutter/material.dart';

class DBEncryptionTile extends StatelessWidget {
  final bool isEncrypted;
  final VoidCallback? onBackupKey;

  const DBEncryptionTile({
    super.key,
    this.isEncrypted = true,
    this.onBackupKey,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        leading: Icon(
          Icons.lock_outline_rounded,
          color: isEncrypted ? Colors.green : Colors.orange,
        ),
        title: const Text('AES-256 Local Database Encryption'),
        subtitle: Text(
          isEncrypted
              ? 'Local Isar/SQLite storage is fully encrypted on disk.'
              : 'Local database is unencrypted.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: TextButton.icon(
          onPressed: onBackupKey,
          icon: const Icon(Icons.key_rounded, size: 16),
          label: const Text('Backup Key'),
        ),
      ),
    );
  }
}
