import 'package:isar/isar.dart';
import '../../../../domain/entities/space_entity.dart';
import '../../../../domain/repositories/space_repository.dart';
import '../models/space_model.dart';
import '../models/settings_model.dart';
import '../fast_hash.dart';

class IsarSpaceRepository implements SpaceRepository {
  final Isar isar;

  IsarSpaceRepository(this.isar);

  @override
  Future<List<SpaceEntity>> getSpaces() async {
    final models = await isar.spaceModels.where().findAll();
    if (models.isEmpty) {
      final defaultSpace = SpaceEntity(
        id: 'spc_q4_strategy',
        name: 'Q4 Product Strategy',
        description: 'Main product roadmap and strategic initiatives.',
        icon: '🚀',
        color: '#4F46E5',
        category: SpaceCategory.work,
        isFeatured: true,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now(),
      );
      await createSpace(defaultSpace);
      await setActiveSpace(defaultSpace.id);
      return [defaultSpace];
    }
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<SpaceEntity?> getSpaceById(String id) async {
    final model = await isar.spaceModels.get(fastHash(id));
    return model?.toEntity();
  }

  @override
  Future<SpaceEntity> createSpace(SpaceEntity space) async {
    final model = SpaceModel.fromEntity(space);
    await isar.writeTxn(() async {
      await isar.spaceModels.put(model);
    });
    return space;
  }

  @override
  Future<SpaceEntity> updateSpace(SpaceEntity space) async {
    final model = SpaceModel.fromEntity(space);
    await isar.writeTxn(() async {
      await isar.spaceModels.put(model);
    });
    return space;
  }

  @override
  Future<void> deleteSpace(String id) async {
    await isar.writeTxn(() async {
      await isar.spaceModels.delete(fastHash(id));
    });
  }

  @override
  Future<SpaceEntity?> getActiveSpace() async {
    final spaces = await getSpaces();
    final settingsModel = await isar.settingsModels.get(fastHash('global_user_settings'));
    final activeId = settingsModel?.activeSpaceId;
    if (activeId != null) {
      try {
        return spaces.firstWhere((s) => s.id == activeId);
      } catch (_) {}
    }
    return spaces.isNotEmpty ? spaces.first : null;
  }

  @override
  Future<void> setActiveSpace(String spaceId) async {
    await isar.writeTxn(() async {
      final current = await isar.settingsModels.get(fastHash('global_user_settings'));
      if (current != null) {
        final updated = SettingsModel(
          id: current.id,
          theme: current.theme,
          language: current.language,
          notificationsEnabled: current.notificationsEnabled,
          soundEnabled: current.soundEnabled,
          aiAutoSuggestions: current.aiAutoSuggestions,
          defaultSpaceId: current.defaultSpaceId,
          activeSpaceId: spaceId,
          autoSaveInterval: current.autoSaveInterval,
          createdAt: current.createdAt,
          updatedAt: DateTime.now(),
        );
        await isar.settingsModels.put(updated);
      } else {
        final newSettings = SettingsModel(
          id: 'global_user_settings',
          activeSpaceId: spaceId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await isar.settingsModels.put(newSettings);
      }
    });
  }
}
