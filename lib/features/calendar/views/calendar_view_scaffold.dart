import 'package:flutter/material.dart';

enum CalendarViewMode { agenda, day, week, month }

class CalendarViewScaffold extends StatefulWidget {
  final CalendarViewMode initialMode;
  final DateTime? selectedDate;
  final ValueChanged<CalendarViewMode>? onViewModeChanged;
  final ValueChanged<DateTime>? onDateSelected;

  const CalendarViewScaffold({
    super.key,
    this.initialMode = CalendarViewMode.agenda,
    this.selectedDate,
    this.onViewModeChanged,
    this.onDateSelected,
  });

  @override
  State<CalendarViewScaffold> createState() => _CalendarViewScaffoldState();
}

class _CalendarViewScaffoldState extends State<CalendarViewScaffold> {
  late CalendarViewMode _currentMode;
  late DateTime _focusedDate;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.initialMode;
    _focusedDate = widget.selectedDate ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.calendar_month_rounded, size: 24),
            const SizedBox(width: 10),
            Text(
              _formatHeaderDate(_focusedDate),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.today_rounded),
            tooltip: 'Go to Today',
            onPressed: () {
              setState(() {
                _focusedDate = DateTime.now();
              });
              if (widget.onDateSelected != null) {
                widget.onDateSelected!(_focusedDate);
              }
            },
          ),
          SegmentedButton<CalendarViewMode>(
            segments: const [
              ButtonSegment(
                value: CalendarViewMode.agenda,
                label: Text('Agenda'),
                icon: Icon(Icons.view_agenda_outlined, size: 16),
              ),
              ButtonSegment(
                value: CalendarViewMode.day,
                label: Text('Day'),
                icon: Icon(Icons.view_day_outlined, size: 16),
              ),
              ButtonSegment(
                value: CalendarViewMode.week,
                label: Text('Week'),
                icon: Icon(Icons.view_week_outlined, size: 16),
              ),
              ButtonSegment(
                value: CalendarViewMode.month,
                label: Text('Month'),
                icon: Icon(Icons.calendar_view_month_outlined, size: 16),
              ),
            ],
            selected: {_currentMode},
            onSelectionChanged: (newSelection) {
              setState(() {
                _currentMode = newSelection.first;
              });
              if (widget.onViewModeChanged != null) {
                widget.onViewModeChanged!(_currentMode);
              }
            },
            showSelectedIcon: false,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Container(
        color: theme.colorScheme.surface,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getModeIcon(_currentMode),
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                '${_currentMode.name.toUpperCase()} VIEW',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Showing calendar events for ${_focusedDate.year}-${_focusedDate.month.toString().padLeft(2, '0')}-${_focusedDate.day.toString().padLeft(2, '0')}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getModeIcon(CalendarViewMode mode) {
    switch (mode) {
      case CalendarViewMode.agenda:
        return Icons.view_agenda_rounded;
      case CalendarViewMode.day:
        return Icons.view_day_rounded;
      case CalendarViewMode.week:
        return Icons.view_week_rounded;
      case CalendarViewMode.month:
        return Icons.calendar_view_month_rounded;
    }
  }

  String _formatHeaderDate(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
