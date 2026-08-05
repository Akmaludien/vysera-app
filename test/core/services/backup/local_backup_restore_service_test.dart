import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/services/backup/local_backup_restore_service.dart';
import 'package:vysera/features/settings/models/backup_restore_manifest_model.dart';

void main() {
  group('Phase 166-170 LocalBackupRestoreService Tests', () {
    late LocalBackupRestoreService service;

    setUp(() {
      service = LocalBackupRestoreService();
    });

    test('createBackup produces an encrypted manifest with valid metadata', () async {
      final manifest = await service.createBackup();

      expect(manifest.backupId, startsWith('backup_'));
      expect(manifest.appVersion, equals('1.0.0'));
      expect(manifest.scope, equals(BackupScope.fullWorkspace));
      expect(manifest.isEncrypted, isTrue);
      expect(manifest.sizeInBytes, greaterThan(0));
      expect(manifest.checksumHex, isNotEmpty);
      expect(manifest.totalItems, equals(42)); // fullWorkspace simulated count
    });

    test('listBackups returns backups sorted newest first', () async {
      await service.createBackup(scope: BackupScope.settingsOnly);
      await Future.delayed(const Duration(milliseconds: 10));
      await service.createBackup(scope: BackupScope.fullWorkspace);

      final backups = await service.listBackups();

      expect(backups, hasLength(2));
      expect(backups.first.scope, equals(BackupScope.fullWorkspace));
      expect(backups.last.scope, equals(BackupScope.settingsOnly));
      expect(backups.first.createdAt.isAfter(backups.last.createdAt), isTrue);
    });

    test('restoreBackup decrypts and returns original workspace data', () async {
      final manifest = await service.createBackup(
        scope: BackupScope.notesAndTasks,
      );

      final restored = await service.restoreBackup(manifest.backupId);

      expect(restored, isNotNull);
      expect(restored!['scope'], equals('notesAndTasks'));
      expect(restored['notes'], equals(15));
      expect(restored['tasks'], equals(12));
      expect(restored['itemCount'], equals(27));
    });

    test('restoreBackup returns null for non-existent backupId', () async {
      final restored = await service.restoreBackup('nonexistent_id');
      expect(restored, isNull);
    });

    test('deleteBackup removes the backup and returns true', () async {
      final manifest = await service.createBackup();
      expect(service.backupCount, equals(1));

      final deleted = await service.deleteBackup(manifest.backupId);

      expect(deleted, isTrue);
      expect(service.backupCount, equals(0));

      final backups = await service.listBackups();
      expect(backups, isEmpty);
    });

    test('deleteBackup returns false for non-existent backupId', () async {
      final deleted = await service.deleteBackup('nonexistent_id');
      expect(deleted, isFalse);
    });

    test('create-list-restore-delete full roundtrip', () async {
      // Create (with delay to ensure unique millisecond timestamps)
      final m1 = await service.createBackup(scope: BackupScope.fullWorkspace);
      await Future.delayed(const Duration(milliseconds: 10));
      final m2 = await service.createBackup(scope: BackupScope.aiContextOnly);
      expect(service.backupCount, equals(2));

      // List
      final list = await service.listBackups();
      expect(list, hasLength(2));

      // Restore
      final data1 = await service.restoreBackup(m1.backupId);
      expect(data1, isNotNull);
      expect(data1!['scope'], equals('fullWorkspace'));

      final data2 = await service.restoreBackup(m2.backupId);
      expect(data2, isNotNull);
      expect(data2!['scope'], equals('aiContextOnly'));

      // Delete
      await service.deleteBackup(m1.backupId);
      expect(service.backupCount, equals(1));

      await service.deleteBackup(m2.backupId);
      expect(service.backupCount, equals(0));
    });

    test('formattedSize displays human-readable file size', () async {
      final manifest = await service.createBackup();
      // Manifest sizeInBytes should be > 0 and formattedSize should be readable
      expect(manifest.formattedSize, isNotEmpty);
      expect(manifest.formattedSize, isNot(equals('0 B')));
    });

    test('BackupRestoreManifestModel JSON roundtrip', () async {
      final manifest = await service.createBackup();

      final json = manifest.toJson();
      final restored = BackupRestoreManifestModel.fromJson(json);

      expect(restored.backupId, equals(manifest.backupId));
      expect(restored.appVersion, equals(manifest.appVersion));
      expect(restored.scope, equals(manifest.scope));
      expect(restored.totalItems, equals(manifest.totalItems));
      expect(restored.sizeInBytes, equals(manifest.sizeInBytes));
      expect(restored.isEncrypted, equals(manifest.isEncrypted));
      expect(restored.checksumHex, equals(manifest.checksumHex));
    });
  });
}
