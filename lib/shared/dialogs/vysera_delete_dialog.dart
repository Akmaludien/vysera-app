import 'package:flutter/material.dart';

class VyseraDeleteDialog extends StatelessWidget {
  final String itemName;
  final VoidCallback onDelete;

  const VyseraDeleteDialog({
    super.key,
    required this.itemName,
    required this.onDelete,
  });

  static Future<bool?> show(
    BuildContext context, {
    required String itemName,
    required VoidCallback onDelete,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => VyseraDeleteDialog(itemName: itemName, onDelete: onDelete),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.delete_forever, color: theme.colorScheme.error),
          const SizedBox(width: 8.0),
          const Text('Delete Item'),
        ],
      ),
      content: Text('Are you sure you want to delete "$itemName"? This action cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () {
            Navigator.of(context).pop(true);
            onDelete();
          },
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
