import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../../../core/domain/usecases/quick_capture_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';
import '../../notes/providers/notes_providers.dart';
import '../../tasks/providers/tasks_providers.dart';
import '../../calendar/providers/calendar_providers.dart';

final quickCaptureNoteUseCaseProvider = Provider((ref) => QuickCaptureNoteUseCase(ref.watch(noteRepoProvider)));
final quickCaptureTaskUseCaseProvider = Provider((ref) => QuickCaptureTaskUseCase(ref.watch(taskRepoProvider)));
final quickCaptureCalendarEventUseCaseProvider = Provider((ref) => QuickCaptureCalendarEventUseCase(ref.watch(calendarRepoProvider)));

enum QuickCaptureType { note, task, event }

class QuickCaptureState {
  final QuickCaptureType selectedType;
  final bool isLoading;
  final String? error;

  const QuickCaptureState({
    this.selectedType = QuickCaptureType.task,
    this.isLoading = false,
    this.error,
  });

  QuickCaptureState copyWith({
    QuickCaptureType? selectedType,
    bool? isLoading,
    String? error,
  }) {
    return QuickCaptureState(
      selectedType: selectedType ?? this.selectedType,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class QuickCaptureNotifier extends StateNotifier<QuickCaptureState> {
  final Ref ref;

  QuickCaptureNotifier(this.ref) : super(const QuickCaptureState());

  void setSelectedType(QuickCaptureType type) {
    state = state.copyWith(selectedType: type);
  }

  Future<bool> createNote({
    required String title,
    required String content,
    String? spaceId,
    List<String> tags = const [],
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = ref.read(quickCaptureNoteUseCaseProvider);
    final activeSpace = spaceId ?? ref.read(activeSpaceProvider)?.id;

    final res = await useCase.execute(
      title: title,
      content: content,
      spaceId: activeSpace,
      tags: tags,
    );

    if (res.isSuccess) {
      state = state.copyWith(isLoading: false);
      ref.read(notesNotifierProvider.notifier).loadNotes();
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
      return false;
    }
  }

  Future<bool> createTask({
    required String title,
    required String description,
    String? spaceId,
    TaskPriority priority = TaskPriority.medium,
    String? dueDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = ref.read(quickCaptureTaskUseCaseProvider);
    final activeSpace = spaceId ?? ref.read(activeSpaceProvider)?.id;

    final res = await useCase.execute(
      title: title,
      description: description,
      spaceId: activeSpace,
      priority: priority,
      dueDate: dueDate,
    );

    if (res.isSuccess) {
      state = state.copyWith(isLoading: false);
      ref.read(tasksNotifierProvider.notifier).loadTasks();
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
      return false;
    }
  }

  Future<bool> createEvent({
    required String title,
    required String description,
    String? spaceId,
    required DateTime startTime,
    required DateTime endTime,
    String location = 'Google Meet',
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final useCase = ref.read(quickCaptureCalendarEventUseCaseProvider);
    final activeSpace = spaceId ?? ref.read(activeSpaceProvider)?.id;

    final res = await useCase.execute(
      title: title,
      description: description,
      spaceId: activeSpace,
      startTime: startTime,
      endTime: endTime,
      location: location,
    );

    if (res.isSuccess) {
      state = state.copyWith(isLoading: false);
      ref.read(calendarNotifierProvider.notifier).loadEvents();
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
      return false;
    }
  }
}

final quickCaptureNotifierProvider = StateNotifierProvider<QuickCaptureNotifier, QuickCaptureState>((ref) {
  return QuickCaptureNotifier(ref);
});
