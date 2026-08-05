import '../../../shared/result.dart';
import '../entities/space_entity.dart';
import '../repositories/space_repository.dart';

class GetSpacesUseCase {
  final SpaceRepository repository;
  GetSpacesUseCase(this.repository);

  Future<Result<List<SpaceEntity>, Exception>> execute() async {
    try {
      final spaces = await repository.getSpaces();
      return Result.success(spaces);
    } catch (e) {
      return Result.failure(Exception('Failed to get spaces: $e'));
    }
  }
}

class CreateSpaceUseCase {
  final SpaceRepository repository;
  CreateSpaceUseCase(this.repository);

  Future<Result<SpaceEntity, Exception>> execute(SpaceEntity space) async {
    try {
      final created = await repository.createSpace(space);
      return Result.success(created);
    } catch (e) {
      return Result.failure(Exception('Failed to create space: $e'));
    }
  }
}

class UpdateSpaceUseCase {
  final SpaceRepository repository;
  UpdateSpaceUseCase(this.repository);

  Future<Result<SpaceEntity, Exception>> execute(SpaceEntity space) async {
    try {
      final updated = await repository.updateSpace(space);
      return Result.success(updated);
    } catch (e) {
      return Result.failure(Exception('Failed to update space: $e'));
    }
  }
}

class DeleteSpaceUseCase {
  final SpaceRepository repository;
  DeleteSpaceUseCase(this.repository);

  Future<Result<void, Exception>> execute(String spaceId) async {
    try {
      await repository.deleteSpace(spaceId);
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to delete space: $e'));
    }
  }
}

class SetActiveSpaceUseCase {
  final SpaceRepository repository;
  SetActiveSpaceUseCase(this.repository);

  Future<Result<SpaceEntity, Exception>> execute(String spaceId) async {
    try {
      await repository.setActiveSpace(spaceId);
      final active = await repository.getSpaceById(spaceId);
      if (active != null) {
        return Result.success(active);
      } else {
        return Result.failure(Exception('Space not found'));
      }
    } catch (e) {
      return Result.failure(Exception('Failed to set active space: $e'));
    }
  }
}

class GetActiveSpaceUseCase {
  final SpaceRepository repository;
  GetActiveSpaceUseCase(this.repository);

  Future<Result<SpaceEntity?, Exception>> execute() async {
    try {
      final active = await repository.getActiveSpace();
      return Result.success(active);
    } catch (e) {
      return Result.failure(Exception('Failed to get active space: $e'));
    }
  }
}
