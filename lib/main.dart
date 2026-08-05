import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/data/local/isar/isar_service.dart';
import 'features/today/providers/today_dashboard_providers.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Isar Database Engine at app startup (Phase 29)
  final isarService = await IsarService.init();

  runApp(
    ProviderScope(
      overrides: [
        isarServiceProvider.overrideWithValue(isarService),
      ],
      child: const VyseraApp(),
    ),
  );
}
