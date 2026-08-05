import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/theme/vysera_theme.dart';
import 'package:vysera/core/widgets/vysera_button.dart';
import 'package:vysera/core/widgets/vysera_card.dart';
import 'package:vysera/core/widgets/vysera_skeleton_loader.dart';

void main() {
  group('Phase 41-50 Flutter Foundation UI Components Tests', () {
    testWidgets('VyseraButton renders label and handles tap', (WidgetTester tester) async {
      bool wasTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: Scaffold(
            body: VyseraButton(
              label: 'Click Me',
              onPressed: () {
                wasTapped = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('Click Me'), findsOneWidget);
      await tester.tap(find.text('Click Me'));
      expect(wasTapped, equals(true));
    });

    testWidgets('VyseraCard renders child content', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const Scaffold(
            body: VyseraCard(
              child: Text('Card Content'),
            ),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('VyseraSkeletonLoader renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VyseraTheme.darkTheme,
          home: const Scaffold(
            body: VyseraSkeletonLoader(width: 100, height: 20),
          ),
        ),
      );

      expect(find.byType(VyseraSkeletonLoader), findsOneWidget);
    });
  });
}
