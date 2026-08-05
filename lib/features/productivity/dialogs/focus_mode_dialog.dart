import 'package:flutter/material.dart';

class FocusModeDialog extends StatefulWidget {
  const FocusModeDialog({super.key});

  @override
  State<FocusModeDialog> createState() => _FocusModeDialogState();
}

class _FocusModeDialogState extends State<FocusModeDialog> {
  bool _isRunning = false;
  final int _seconds = 1500; // 25:00

  String _formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Focus Mode — Pomodoro',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                border: Border.all(
                  color: theme.colorScheme.primary,
                  width: 4,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _formatTime(_seconds),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isRunning = !_isRunning;
                    });
                  },
                  icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  label: Text(_isRunning ? 'Pause' : 'Start Focus'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
