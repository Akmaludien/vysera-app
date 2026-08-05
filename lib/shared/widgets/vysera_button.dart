import 'package:flutter/material.dart';

enum VyseraButtonVariant { primary, secondary, outline, ghost, danger }
enum VyseraButtonSize { sm, md, lg }

class VyseraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final VyseraButtonVariant variant;
  final VyseraButtonSize size;
  final bool isLoading;

  const VyseraButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = VyseraButtonVariant.primary,
    this.size = VyseraButtonSize.md,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color bg;
    Color fg;
    BorderSide border = BorderSide.none;

    switch (variant) {
      case VyseraButtonVariant.primary:
        bg = colorScheme.primary;
        fg = colorScheme.onPrimary;
        break;
      case VyseraButtonVariant.secondary:
        bg = colorScheme.secondary;
        fg = Colors.white;
        break;
      case VyseraButtonVariant.outline:
        bg = Colors.transparent;
        fg = colorScheme.onSurface;
        border = BorderSide(color: theme.dividerColor);
        break;
      case VyseraButtonVariant.ghost:
        bg = Colors.transparent;
        fg = colorScheme.onSurface;
        break;
      case VyseraButtonVariant.danger:
        bg = colorScheme.error;
        fg = colorScheme.onError;
        break;
    }

    double height = size == VyseraButtonSize.sm ? 36.0 : size == VyseraButtonSize.lg ? 52.0 : 44.0;
    double fontSize = size == VyseraButtonSize.sm ? 13.0 : size == VyseraButtonSize.lg ? 16.0 : 14.0;

    return SizedBox(
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          side: border,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? SizedBox(
                width: 18.0,
                height: 18.0,
                child: CircularProgressIndicator(strokeWidth: 2.0, color: fg),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: fontSize + 4.0),
                    const SizedBox(width: 8.0),
                  ],
                  Text(label, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600)),
                ],
              ),
      ),
    );
  }
}
