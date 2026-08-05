import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/space_entity.dart';
import '../domain/repositories/space_repository.dart';

/// Riverpod StateNotifier managing the currently active Space in the application.
class ActiveSpaceNotifier extends StateNotifier<SpaceEntity?> {
  final SpaceRepository _spaceRepository;

  ActiveSpaceNotifier(this._spaceRepository) : super(null) {
    initializeActiveSpace();
  }

  /// Load and set the initial active space from repository
  Future<void> initializeActiveSpace() async {
    try {
      final active = await _spaceRepository.getActiveSpace();
      if (active != null) {
        state = active;
      } else {
        final spaces = await _spaceRepository.getSpaces();
        if (spaces.isNotEmpty) {
          await setActiveSpace(spaces.first);
        }
      }
    } catch (_) {
      // Keep state as null if initialization fails
    }
  }

  /// Switch the active space and persist selection
  Future<void> setActiveSpace(SpaceEntity space) async {
    state = space;
    try {
      await _spaceRepository.setActiveSpace(space.id);
    } catch (_) {
      // Preference update failed silently
    }
  }

  /// Clear active space (e.g. during reset or space deletion)
  void clearActiveSpace() {
    state = null;
  }
}
