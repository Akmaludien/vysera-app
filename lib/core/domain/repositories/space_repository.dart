import '../entities/space_entity.dart';

abstract class SpaceRepository {
  Future<List<SpaceEntity>> getSpaces();
  Future<SpaceEntity?> getSpaceById(String id);
  Future<SpaceEntity> createSpace(SpaceEntity space);
  Future<SpaceEntity> updateSpace(SpaceEntity space);
  Future<void> deleteSpace(String id);
  Future<SpaceEntity?> getActiveSpace();
  Future<void> setActiveSpace(String spaceId);
}
