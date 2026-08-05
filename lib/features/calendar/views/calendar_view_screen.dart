import 'package:flutter/material.dart';
import '../providers/calendar_providers.dart';
import '../../../core/widgets/vysera_card.dart';

class CalendarViewScreen extends StatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  State<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends State<CalendarViewScreen> {
  CalendarMode _currentMode = CalendarMode.month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar & Events'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // View Mode Switcher Segmented Button / Chips
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<CalendarMode>(
              segments: const [
                ButtonSegment(value: CalendarMode.agenda, label: Text('Agenda')),
                ButtonSegment(value: CalendarMode.day, label: Text('Day')),
                ButtonSegment(value: CalendarMode.week, label: Text('Week')),
                ButtonSegment(value: CalendarMode.month, label: Text('Month')),
              ],
              selected: {_currentMode},
              onSelectionChanged: (Set<CalendarMode> selection) {
                setState(() {
                  _currentMode = selection.first;
                });
              },
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: VyseraCard(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 64,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Mode Active: ${_currentMode.name.toUpperCase()}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Offline event sync active • Local Storage',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
