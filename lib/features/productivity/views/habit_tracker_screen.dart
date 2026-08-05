import 'package:flutter/material.dart';
import '../providers/habit_tracker_providers.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  final List<HabitItem> _habits = [
    HabitItem(id: 'h1', title: 'Read 15 mins of Architecture Docs', streakDays: 7, isCompletedToday: true),
    HabitItem(id: 'h2', title: 'Daily Code Commit & Review', streakDays: 14, isCompletedToday: false),
    HabitItem(id: 'h3', title: '30 mins Deep Work Focus Session', streakDays: 3, isCompletedToday: false),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker & Routines'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _habits.length,
        itemBuilder: (context, index) {
          final habit = _habits[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: habit.isCompletedToday
                    ? Colors.green.withValues(alpha: 0.2)
                    : theme.colorScheme.surfaceContainerHighest,
                child: Icon(
                  habit.isCompletedToday ? Icons.check_circle_rounded : Icons.local_fire_department_rounded,
                  color: habit.isCompletedToday ? Colors.green : Colors.orange,
                ),
              ),
              title: Text(
                habit.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  decoration: habit.isCompletedToday ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                'Streak: ${habit.streakDays} days 🔥',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: Checkbox(
                value: habit.isCompletedToday,
                onChanged: (val) {
                  setState(() {
                    _habits[index] = habit.copyWith(
                      isCompletedToday: val ?? false,
                      streakDays: (val ?? false) ? habit.streakDays + 1 : habit.streakDays - 1,
                    );
                  });
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
