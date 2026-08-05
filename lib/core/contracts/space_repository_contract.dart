import '../domain/entities/space_entity.dart';
import '../domain/repositories/space_repository.dart';

/// Contract re-export for SpaceRepository to maintain clean cross-module boundaries
abstract class ISpaceRepository implements SpaceRepository {}
