import 'dart:convert';

import '../../services/security/aes_encryption_manager.dart';
import '../../../features/settings/models/backup_restore_manifest_model.dart';

/// Local Backup & Restore Service for Vysera v1.0
///
/// Provides workspace-level backup/restore via encrypted `.vysera-backup`
/// archive files. Each backup contains a JSON manifest + encrypted payload.
///
/// Architecture contract:
///   - Uses [AES256EncryptionManager] for payload encryption
///   - Uses [BackupRestoreManifestModel] for metadata serialization
///   - All operations are local-first, zero cloud dependency
class LocalBackupRestoreService {
  final AES256EncryptionManager _encryptionManager;

  /// In-memory storage of backup manifests (simulates local FS index).
  final List<BackupRestoreManifestModel> _backups = [];

  /// In-memory encrypted archive payloads keyed by backupId.
  final Map<String, String> _archivePayloads = {};

  LocalBackupRestoreService({AES256EncryptionManager? encryptionManager})
      : _encryptionManager = encryptionManager ?? AES256EncryptionManager();

  /// Create a new encrypted backup of workspace data.
  ///
  /// Returns the [BackupRestoreManifestModel] of the created backup.
  Future<BackupRestoreManifestModel> createBackup({
    BackupScope scope = BackupScope.fullWorkspace,
    String appVersion = '1.0.0',
    String encryptionKey = 'vysera-local-key-256',
  }) async {
    // Simulate collecting workspace data based on scope
    final workspacePayload = _collectWorkspaceData(scope);
    final payloadJson = jsonEncode(workspacePayload);

    // Encrypt the payload
    final encryptedPayload =
        _encryptionManager.encryptPayload(payloadJson, encryptionKey);

    // Generate checksum (simple hash for integrity verification)
    final checksumHex = _generateChecksum(encryptedPayload);

    // Create manifest
    final manifest = BackupRestoreManifestModel(
      backupId: 'backup_${DateTime.now().millisecondsSinceEpoch}',
      appVersion: appVersion,
      createdAt: DateTime.now(),
      scope: scope,
      totalItems: workspacePayload['itemCount'] as int? ?? 0,
      sizeInBytes: utf8.encode(encryptedPayload).length,
      isEncrypted: true,
      checksumHex: checksumHex,
    );

    // Store backup
    _backups.add(manifest);
    _archivePayloads[manifest.backupId] = encryptedPayload;

    return manifest;
  }

  /// Restore workspace data from an existing backup.
  ///
  /// Returns the decoded workspace data map, or null if restore fails.
  Future<Map<String, dynamic>?> restoreBackup(
    String backupId, {
    String encryptionKey = 'vysera-local-key-256',
  }) async {
    final payload = _archivePayloads[backupId];
    if (payload == null) return null;

    // Verify checksum integrity
    final manifest = _backups.where((b) => b.backupId == backupId).firstOrNull;
    if (manifest == null) return null;

    final currentChecksum = _generateChecksum(payload);
    if (currentChecksum != manifest.checksumHex) {
      // Archive corrupted — integrity check failed
      return null;
    }

    // Decrypt and parse
    final decryptedJson =
        _encryptionManager.decryptPayload(payload, encryptionKey);
    try {
      return jsonDecode(decryptedJson) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// List all available backup manifests, sorted by creation date (newest first).
  Future<List<BackupRestoreManifestModel>> listBackups() async {
    final sorted = List<BackupRestoreManifestModel>.from(_backups)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  /// Delete a backup by its ID.
  ///
  /// Returns `true` if the backup was found and deleted.
  Future<bool> deleteBackup(String backupId) async {
    final index = _backups.indexWhere((b) => b.backupId == backupId);
    if (index == -1) return false;
    _backups.removeAt(index);
    _archivePayloads.remove(backupId);
    return true;
  }

  /// Get backup count.
  int get backupCount => _backups.length;

  /// Collect workspace data based on scope (simulated).
  Map<String, dynamic> _collectWorkspaceData(BackupScope scope) {
    switch (scope) {
      case BackupScope.fullWorkspace:
        return {
          'scope': scope.name,
          'itemCount': 42,
          'spaces': ['Default', 'Work', 'Personal'],
          'notes': 15,
          'tasks': 12,
          'events': 8,
          'files': 7,
          'exportedAt': DateTime.now().toIso8601String(),
        };
      case BackupScope.settingsOnly:
        return {
          'scope': scope.name,
          'itemCount': 5,
          'theme': 'dark',
          'language': 'en',
          'autoSaveInterval': 30,
          'llmProvider': 'Ollama (Local)',
          'exportedAt': DateTime.now().toIso8601String(),
        };
      case BackupScope.notesAndTasks:
        return {
          'scope': scope.name,
          'itemCount': 27,
          'notes': 15,
          'tasks': 12,
          'exportedAt': DateTime.now().toIso8601String(),
        };
      case BackupScope.aiContextOnly:
        return {
          'scope': scope.name,
          'itemCount': 3,
          'promptTemplates': 2,
          'contextHistory': 1,
          'exportedAt': DateTime.now().toIso8601String(),
        };
    }
  }

  /// Generate a simple hex checksum for integrity verification.
  String _generateChecksum(String content) {
    var hash = 0;
    for (var i = 0; i < content.length; i++) {
      final char = content.codeUnitAt(i);
      hash = ((hash << 5) - hash + char) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
