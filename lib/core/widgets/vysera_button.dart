import 'package:flutter/material.dart';

enum VyseraButtonVariant { primary, secondary, outline, text }

class VyseraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final VyseraButtonVariant variant;
  final bool isLoading;

  const VyseraButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = VyseraButtonVariant.primary,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
    }

    switch (variant) {
      case VyseraButtonVariant.primary:
        return ElevatedButton.icon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
          label: Text(label),
        );
      case VyseraButtonVariant.secondary:
        return FilledButton.tonalIcon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
          label: Text(label),
        );
      case VyseraButtonVariant.outline:
        return OutlinedButton.icon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
          label: Text(label),
        );
      case VyseraButtonVariant.text:
        return TextButton.icon(
          onPressed: onPressed,
          icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
          label: Text(label),
        );
    }
  }
}
