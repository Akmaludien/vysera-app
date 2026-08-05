import 'base_entity.dart';

class SettingsEntity extends BaseEntity {
  final String theme; // 'light' | 'dark' | 'system'
  final String language; // 'id' | 'en'
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool aiAutoSuggestions;
  final String? defaultSpaceId;
  final int autoSaveInterval;

  const SettingsEntity({
    required super.id,
    this.theme = 'light',
    this.language = 'id',
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.aiAutoSuggestions = true,
    this.defaultSpaceId,
    this.autoSaveInterval = 30,
    required super.createdAt,
    required super.updatedAt,
  });

  SettingsEntity copyWith({
    String? theme,
    String? language,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? aiAutoSuggestions,
    String? defaultSpaceId,
    int? autoSaveInterval,
    DateTime? updatedAt,
  }) {
    return SettingsEntity(
      id: id,
      theme: theme ?? this.theme,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      aiAutoSuggestions: aiAutoSuggestions ?? this.aiAutoSuggestions,
      defaultSpaceId: defaultSpaceId ?? this.defaultSpaceId,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'theme': theme,
        'language': language,
        'notificationsEnabled': notificationsEnabled,
        'soundEnabled': soundEnabled,
        'aiAutoSuggestions': aiAutoSuggestions,
        'defaultSpaceId': defaultSpaceId,
        'autoSaveInterval': autoSaveInterval,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SettingsEntity.fromJson(Map<String, dynamic> json) => SettingsEntity(
        id: json['id'] as String? ?? 'global_user_settings',
        theme: json['theme'] as String? ?? 'light',
        language: json['language'] as String? ?? 'id',
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
        soundEnabled: json['soundEnabled'] as bool? ?? true,
        aiAutoSuggestions: json['aiAutoSuggestions'] as bool? ?? true,
        defaultSpaceId: json['defaultSpaceId'] as String?,
        autoSaveInterval: json['autoSaveInterval'] as int? ?? 30,
        createdAt: DateTime.parse(json['createdAt'] as String? ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(json['updatedAt'] as String? ?? DateTime.now().toIso8601String()),
      );
}
