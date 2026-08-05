import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/theme/vysera_theme.dart';
import 'package:vysera/features/productivity/views/habit_tracker_screen.dart';
import 'package:vysera/features/productivity/dialogs/focus_mode_dialog.dart';

void main() {
  group('Phase 116-125 Advanced Productivity Widget Tests', () {
    testWidgets('HabitTrackerScreen renders habit list items and streak counters', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const HabitTrackerScreen(),
        ),
      );

      expect(find.text('Habit Tracker & Routines'), findsOneWidget);
      expect(find.text('Read 15 mins of Architecture Docs'), findsOneWidget);
      expect(find.text('Streak: 7 days 🔥'), findsOneWidget);
    });

    testWidgets('FocusModeDialog renders Pomodoro timer ring and controls', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const Scaffold(
            body: FocusModeDialog(),
          ),
        ),
      );

      expect(find.text('Focus Mode — Pomodoro'), findsOneWidget);
      expect(find.text('25:00'), findsOneWidget);
      expect(find.text('Start Focus'), findsOneWidget);
    });
  });
}
