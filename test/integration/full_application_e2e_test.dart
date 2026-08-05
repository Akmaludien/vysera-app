import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/services/profiling/performance_profiler_service.dart';
import 'package:vysera/core/services/database/local_database_service.dart';
import 'package:vysera/core/services/security/aes_encryption_manager.dart';
import 'package:vysera/core/services/security/secure_key_storage.dart';

void main() {
  group('Phase 156-165 Full Application E2E & Performance Integration Tests', () {
    late PerformanceProfilerService profiler;
    late LocalDatabaseService dbService;

    setUp(() {
      profiler = PerformanceProfilerService();
      dbService = LocalDatabaseService(
        keyStorage: SecureKeyStorage(),
        encryptionManager: AES256EncryptionManager(),
      );
    });

    test('PerformanceProfilerService records metrics and computes average latency', () {
      profiler.recordMetric('db_encrypt_ms', 0.8);
      profiler.recordMetric('db_encrypt_ms', 1.2);
      expect(profiler.totalRecordedMetrics, equals(2));
      expect(profiler.getAverageMetricMs('db_encrypt_ms'), equals(1.0));
    });

    test('Full E2E workflow: initialize database, encrypt record, and profile performance', () async {
      final stopwatch = Stopwatch()..start();
      await dbService.initialize();
      await dbService.putEncrypted('e2e_note_1', 'End-to-End Encryption Integrity Test');
      stopwatch.stop();

      profiler.recordMetric('e2e_workflow_ms', stopwatch.elapsedMilliseconds.toDouble());
      expect(await dbService.getDecrypted('e2e_note_1'), equals('End-to-End Encryption Integrity Test'));
      expect(profiler.totalRecordedMetrics, equals(1));
    });
  });
}
