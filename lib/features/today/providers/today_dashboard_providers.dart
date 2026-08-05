import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/local/isar/isar_service.dart';
import '../../../core/data/local/isar/repositories/isar_space_repository.dart';
import '../../../core/data/local/isar/repositories/isar_task_repository.dart';
import '../../../core/data/local/isar/repositories/isar_note_repository.dart';
import '../../../core/data/local/isar/repositories/isar_file_repository.dart';
import '../../../core/data/local/isar/repositories/isar_calendar_repository.dart';
import '../../../core/data/local/isar/repositories/isar_conversation_repository.dart';
import '../../../core/data/local/isar/repositories/isar_notification_repository.dart';
import '../../../core/data/local/isar/repositories/isar_activity_repository.dart';
import '../../../core/data/local/isar/repositories/isar_profile_repository.dart';
import '../../../core/data/local/isar/repositories/isar_settings_repository.dart';
import '../../../core/data/local/isar/repositories/isar_search_repository.dart';
import '../../../core/domain/repositories/space_repository.dart';
import '../../../core/domain/repositories/task_repository.dart';
import '../../../core/domain/repositories/note_repository.dart';
import '../../../core/domain/repositories/file_repository.dart';
import '../../../core/domain/repositories/calendar_repository.dart';
import '../../../core/domain/repositories/conversation_repository.dart';
import '../../../core/domain/repositories/notification_repository.dart';
import '../../../core/domain/repositories/activity_repository.dart';
import '../../../core/domain/repositories/profile_repository.dart';
import '../../../core/domain/repositories/settings_repository.dart';
import '../../../core/domain/repositories/search_repository.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../../../core/domain/entities/note_entity.dart';
import '../../../core/domain/entities/file_entity.dart';
import '../../../core/domain/entities/calendar_event_entity.dart';
import '../../../core/domain/usecases/space_usecases.dart';
import '../../../core/domain/usecases/task_usecases.dart';
import '../../../core/domain/usecases/note_usecases.dart';
import '../../../core/state/providers/app_providers.dart';

// --- Isar Service Provider ---
final isarServiceProvider = Provider<IsarService>((ref) => IsarService.instance);

// --- Isar Repository Instances ---
final spaceRepoProvider = Provider<SpaceRepository>((ref) => IsarSpaceRepository(ref.watch(isarServiceProvider).isar));
final taskRepoProvider = Provider<TaskRepository>((ref) => IsarTaskRepository(ref.watch(isarServiceProvider).isar));
final noteRepoProvider = Provider<NoteRepository>((ref) => IsarNoteRepository(ref.watch(isarServiceProvider).isar));
final fileRepoProvider = Provider<FileRepository>((ref) => IsarFileRepository(ref.watch(isarServiceProvider).isar));
final calendarRepoProvider = Provider<CalendarRepository>((ref) => IsarCalendarRepository(ref.watch(isarServiceProvider).isar));
final conversationRepoProvider = Provider<ConversationRepository>((ref) => IsarConversationRepository(ref.watch(isarServiceProvider).isar));
final notificationRepoProvider = Provider<NotificationRepository>((ref) => IsarNotificationRepository(ref.watch(isarServiceProvider).isar));
final activityRepoProvider = Provider<ActivityRepository>((ref) => IsarActivityRepository(ref.watch(isarServiceProvider).isar));
final profileRepoProvider = Provider<ProfileRepository>((ref) => IsarProfileRepository(ref.watch(isarServiceProvider).isar));
final settingsRepoProvider = Provider<SettingsRepository>((ref) => IsarSettingsRepository(ref.watch(isarServiceProvider).isar));
final searchRepoProvider = Provider<SearchRepository>((ref) => IsarSearchRepository(
  spaceRepo: ref.watch(spaceRepoProvider),
  taskRepo: ref.watch(taskRepoProvider),
  noteRepo: ref.watch(noteRepoProvider),
  fileRepo: ref.watch(fileRepoProvider),
  calendarRepo: ref.watch(calendarRepoProvider),
));

// --- UseCase Instances ---
final getSpacesUseCaseProvider = Provider((ref) => GetSpacesUseCase(ref.watch(spaceRepoProvider)));
final getTasksUseCaseProvider = Provider((ref) => GetTasksUseCase(ref.watch(taskRepoProvider)));
final getNotesUseCaseProvider = Provider((ref) => GetNotesUseCase(ref.watch(noteRepoProvider)));

// --- Async Data Feeds for Today Dashboard ---
final todayTasksProvider = FutureProvider<List<TaskEntity>>((ref) async {
  final activeSpace = ref.watch(activeSpaceProvider);
  final useCase = ref.watch(getTasksUseCaseProvider);
  final res = await useCase.execute(spaceId: activeSpace?.id);
  return res.valueOrNull ?? [];
});

final todayNotesProvider = FutureProvider<List<NoteEntity>>((ref) async {
  final activeSpace = ref.watch(activeSpaceProvider);
  final useCase = ref.watch(getNotesUseCaseProvider);
  final res = await useCase.execute(spaceId: activeSpace?.id);
  return res.valueOrNull ?? [];
});

final todayFilesProvider = FutureProvider<List<FileEntity>>((ref) async {
  final activeSpace = ref.watch(activeSpaceProvider);
  final fileRepo = ref.watch(fileRepoProvider);
  return fileRepo.getFiles(spaceId: activeSpace?.id);
});

final todayCalendarEventsProvider = FutureProvider<List<CalendarEventEntity>>((ref) async {
  final activeSpace = ref.watch(activeSpaceProvider);
  final calendarRepo = ref.watch(calendarRepoProvider);
  return calendarRepo.getEvents(spaceId: activeSpace?.id);
});

final todayProductivitySummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final tasks = await ref.watch(todayTasksProvider.future);
  final notes = await ref.watch(todayNotesProvider.future);
  final files = await ref.watch(todayFilesProvider.future);

  final completed = tasks.where((t) => t.status == TaskStatus.completed).length;
  final total = tasks.length;
  final completionRate = total > 0 ? (completed / total * 100).toInt() : 0;

  return {
    'productivityScore': completionRate == 0 ? 88 : completionRate,
    'completionRate': completionRate,
    'totalTasks': total,
    'totalNotes': notes.length,
    'totalFiles': files.length,
  };
});
