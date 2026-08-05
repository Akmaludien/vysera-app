import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/theme/vysera_theme.dart';
import 'package:vysera/features/today/views/today_dashboard_screen.dart';
import 'package:vysera/features/spaces/views/space_list_screen.dart';

void main() {
  group('Phase 51-55 Today & Spaces Feature Migration Tests', () {
    testWidgets('TodayDashboardScreen renders greeting and stats cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const TodayDashboardScreen(),
        ),
      );

      expect(find.text('Today Dashboard'), findsOneWidget);
      expect(find.text('Tasks Completed'), findsOneWidget);
      expect(find.text('Pending Tasks'), findsOneWidget);
    });

    testWidgets('SpaceListScreen renders category chips and spaces list', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const SpaceListScreen(),
        ),
      );

      expect(find.text('Spaces Management'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Vysera Core Engineering'), findsOneWidget);
    });
  });
}
