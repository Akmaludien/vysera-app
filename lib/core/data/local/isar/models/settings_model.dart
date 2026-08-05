import 'package:isar/isar.dart';
import '../../../../domain/entities/settings_entity.dart';
import '../fast_hash.dart';

part 'settings_model.g.dart';

@collection
class SettingsModel {
  Id get isarId => fastHash(id);

  @Index(unique: true, replace: true)
  final String id;
  final String theme;
  final String language;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool aiAutoSuggestions;
  final String? defaultSpaceId;
  final String? activeSpaceId;
  final int autoSaveInterval;
  final DateTime createdAt;
  final DateTime updatedAt;

  SettingsModel({
    required this.id,
    this.theme = 'light',
    this.language = 'id',
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.aiAutoSuggestions = true,
    this.defaultSpaceId,
    this.activeSpaceId,
    this.autoSaveInterval = 30,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SettingsModel.fromEntity(SettingsEntity entity, {String? activeSpaceId}) {
    return SettingsModel(
      id: entity.id,
      theme: entity.theme,
      language: entity.language,
      notificationsEnabled: entity.notificationsEnabled,
      soundEnabled: entity.soundEnabled,
      aiAutoSuggestions: entity.aiAutoSuggestions,
      defaultSpaceId: entity.defaultSpaceId,
      activeSpaceId: activeSpaceId,
      autoSaveInterval: entity.autoSaveInterval,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  SettingsEntity toEntity() {
    return SettingsEntity(
      id: id,
      theme: theme,
      language: language,
      notificationsEnabled: notificationsEnabled,
      soundEnabled: soundEnabled,
      aiAutoSuggestions: aiAutoSuggestions,
      defaultSpaceId: defaultSpaceId,
      autoSaveInterval: autoSaveInterval,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
