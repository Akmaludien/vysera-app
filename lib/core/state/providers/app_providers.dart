import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/space_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/settings_entity.dart';

// --- Active Space State Provider ---
final activeSpaceProvider = StateProvider<SpaceEntity?>((ref) => null);

// --- Settings State Provider ---
final settingsProvider = StateProvider<SettingsEntity>((ref) => SettingsEntity(
  id: 'global_settings',
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
));

// --- Tasks List Provider ---
final tasksProvider = StateProvider<List<TaskEntity>>((ref) => []);

// --- Notes List Provider ---
final notesProvider = StateProvider<List<NoteEntity>>((ref) => []);
