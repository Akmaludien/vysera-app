import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/theme/vysera_theme.dart';
import 'package:vysera/features/notes/views/note_list_screen.dart';
import 'package:vysera/features/tasks/views/task_list_screen.dart';

void main() {
  group('Phase 56-60 Notes & Tasks Migration Tests', () {
    testWidgets('NoteListScreen renders title and search field', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const NoteListScreen(),
        ),
      );

      expect(find.text('Notes'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Antigravity Architecture Spec'), findsOneWidget);
    });

    testWidgets('TaskListScreen renders priority filter chips and task items', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const TaskListScreen(),
        ),
      );

      expect(find.text('Tasks & Checklist'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('High Priority'), findsOneWidget);
      expect(find.text('Complete Phase 56-60 Flutter Migration'), findsOneWidget);
    });
  });
}
