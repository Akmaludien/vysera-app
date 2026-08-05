/// Types of Local Backup Data Scope
enum BackupScope {
  fullWorkspace(label: 'Seluruh Workspace & Catatan'),
  settingsOnly(label: 'Pengaturan & Konfigurasi'),
  notesAndTasks(label: 'Catatan, Tasks & Spaces'),
  aiContextOnly(label: 'Context Engine & Prompt Templates');

  final String label;
  const BackupScope({required this.label});
}

/// Independent Model for Local Backup & Restore Metadata Manifest
class BackupRestoreManifestModel {
  final String backupId;
  final String appVersion;
  final DateTime createdAt;
  final BackupScope scope;
  final int totalItems;
  final int sizeInBytes;
  final bool isEncrypted;
  final String checksumHex;

  const BackupRestoreManifestModel({
    required this.backupId,
    required this.appVersion,
    required this.createdAt,
    this.scope = BackupScope.fullWorkspace,
    this.totalItems = 0,
    this.sizeInBytes = 0,
    this.isEncrypted = true,
    required this.checksumHex,
  });

  String get formattedSize {
    if (sizeInBytes < 1024) {
      return '$sizeInBytes B';
    }
    if (sizeInBytes < 1024 * 1024) {
      return '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Map<String, dynamic> toJson() => {
        'backupId': backupId,
        'appVersion': appVersion,
        'createdAt': createdAt.toIso8601String(),
        'scope': scope.name,
        'totalItems': totalItems,
        'sizeInBytes': sizeInBytes,
        'isEncrypted': isEncrypted,
        'checksumHex': checksumHex,
      };

  factory BackupRestoreManifestModel.fromJson(Map<String, dynamic> json) {
    return BackupRestoreManifestModel(
      backupId: json['backupId'] as String? ?? 'backup_unknown',
      appVersion: json['appVersion'] as String? ?? '1.0.0',
      createdAt: DateTime.parse(
          json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
      scope: BackupScope.values.firstWhere(
        (e) => e.name == json['scope'],
        orElse: () => BackupScope.fullWorkspace,
      ),
      totalItems: json['totalItems'] as int? ?? 0,
      sizeInBytes: json['sizeInBytes'] as int? ?? 0,
      isEncrypted: json['isEncrypted'] as bool? ?? true,
      checksumHex: json['checksumHex'] as String? ?? '',
    );
  }
}
