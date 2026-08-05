import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/theme/vysera_theme.dart';
import 'package:vysera/features/settings/views/settings_screen.dart';
import 'package:vysera/features/search/dialogs/global_search_dialog.dart';

void main() {
  group('Phase 66-75 Settings & Global Search Migration Tests', () {
    testWidgets('SettingsScreen renders BYO key tiles and plugins section', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const SettingsScreen(),
        ),
      );

      expect(find.text('Settings & Configuration'), findsOneWidget);
      expect(find.text('BYO AI Provider Keys'), findsOneWidget);
      expect(find.text('Local Plugins & Extensions'), findsOneWidget);
    });

    testWidgets('GlobalSearchDialog renders title and category chips', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const Scaffold(
            body: GlobalSearchDialog(),
          ),
        ),
      );

      expect(find.text('ALL'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });
  });
}
