import 'package:flutter/material.dart';

class VyseraGenericModal extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;

  const VyseraGenericModal({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Widget child,
    List<Widget>? actions,
  }) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => VyseraGenericModal(title: title, actions: actions, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: child),
      actions: actions,
    );
  }
}
