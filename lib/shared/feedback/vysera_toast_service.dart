import 'package:flutter/material.dart';

enum VyseraToastType { success, info, warning, error }

class VyseraToastService {
  static void show(
    BuildContext context, {
    required String message,
    VyseraToastType type = VyseraToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final theme = Theme.of(context);
    Color bg;
    IconData icon;

    switch (type) {
      case VyseraToastType.success:
        bg = const Color(0xFF059669);
        icon = Icons.check_circle_outline;
        break;
      case VyseraToastType.info:
        bg = theme.colorScheme.primary;
        icon = Icons.info_outline;
        break;
      case VyseraToastType.warning:
        bg = const Color(0xFFD97706);
        icon = Icons.warning_amber_outlined;
        break;
      case VyseraToastType.error:
        bg = theme.colorScheme.error;
        icon = Icons.error_outline;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20.0),
            const SizedBox(width: 10.0),
            Expanded(child: Text(message, style: const TextStyle(color: Colors.white))),
          ],
        ),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        duration: duration,
      ),
    );
  }
}
