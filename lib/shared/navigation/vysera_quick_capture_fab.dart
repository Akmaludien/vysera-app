import 'package:flutter/material.dart';

class VyseraQuickCaptureFab extends StatelessWidget {
  final VoidCallback onPressed;

  const VyseraQuickCaptureFab({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      icon: const Icon(Icons.flash_on),
      label: const Text('Quick Capture'),
    );
  }
}
