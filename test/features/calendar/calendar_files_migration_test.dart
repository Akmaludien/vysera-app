import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/theme/vysera_theme.dart';
import 'package:vysera/features/calendar/views/calendar_view_screen.dart';
import 'package:vysera/features/files/views/file_explorer_screen.dart';

void main() {
  group('Phase 61-65 Calendar & Files Migration Tests', () {
    testWidgets('CalendarViewScreen renders mode switcher segments', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const CalendarViewScreen(),
        ),
      );

      expect(find.text('Calendar & Events'), findsOneWidget);
      expect(find.text('Agenda'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);
    });

    testWidgets('FileExplorerScreen renders file tag chips and file tiles', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const FileExplorerScreen(),
        ),
      );

      expect(find.text('File Explorer'), findsOneWidget);
      expect(find.text('#All Files'), findsOneWidget);
      expect(find.text('Antigravity_Architecture.pdf'), findsOneWidget);
    });
  });
}
