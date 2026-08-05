import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/activity_entity.dart';
import '../../../core/domain/usecases/activity_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';

final getTimelineUseCaseProvider = Provider((ref) => GetTimelineUseCase(ref.watch(activityRepoProvider)));
final logActivityUseCaseProvider = Provider((ref) => LogActivityUseCase(ref.watch(activityRepoProvider)));
final clearActivityUseCaseProvider = Provider((ref) => ClearActivityUseCase(ref.watch(activityRepoProvider)));

class ActivityState {
  final List<ActivityEntity> activities;
  final Map<String, List<ActivityEntity>> groupedActivities;
  final String filter; // 'all' | 'today' | 'thisWeek' | 'thisMonth' | 'complete' | 'create' | 'aiAction'
  final ActivityEntity? selectedActivity;
  final bool isLoading;
  final String? error;

  const ActivityState({
    this.activities = const [],
    this.groupedActivities = const {},
    this.filter = 'all',
    this.selectedActivity,
    this.isLoading = false,
    this.error,
  });

  ActivityState copyWith({
    List<ActivityEntity>? activities,
    Map<String, List<ActivityEntity>>? groupedActivities,
    String? filter,
    ActivityEntity? selectedActivity,
    bool clearSelected = false,
    bool? isLoading,
    String? error,
  }) {
    return ActivityState(
      activities: activities ?? this.activities,
      groupedActivities: groupedActivities ?? this.groupedActivities,
      filter: filter ?? this.filter,
      selectedActivity: clearSelected ? null : (selectedActivity ?? this.selectedActivity),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ActivityNotifier extends StateNotifier<ActivityState> {
  final Ref ref;

  ActivityNotifier(this.ref) : super(const ActivityState()) {
    loadTimeline();
  }

  Future<void> loadTimeline() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final useCase = ref.read(getTimelineUseCaseProvider);

    final res = await useCase.execute(spaceId: activeSpace?.id);

    if (res.isSuccess) {
      final list = res.valueOrNull ?? [];
      final filtered = _applyFilter(list, state.filter);
      final grouped = _groupActivities(filtered);

      state = state.copyWith(
        activities: list,
        groupedActivities: grouped,
        selectedActivity: filtered.isNotEmpty ? filtered.first : null,
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  void setFilter(String newFilter) {
    final filtered = _applyFilter(state.activities, newFilter);
    final grouped = _groupActivities(filtered);

    state = state.copyWith(
      filter: newFilter,
      groupedActivities: grouped,
      selectedActivity: filtered.isNotEmpty ? filtered.first : null,
    );
  }

  void selectActivity(ActivityEntity act) {
    state = state.copyWith(selectedActivity: act);
  }

  List<ActivityEntity> _applyFilter(List<ActivityEntity> list, String f) {
    final now = DateTime.now();

    if (f == 'today') {
      return list.where((a) => a.timestamp.year == now.year && a.timestamp.month == now.month && a.timestamp.day == now.day).toList();
    } else if (f == 'thisWeek') {
      final weekAgo = now.subtract(const Duration(days: 7));
      return list.where((a) => a.timestamp.isAfter(weekAgo)).toList();
    } else if (f == 'thisMonth') {
      return list.where((a) => a.timestamp.year == now.year && a.timestamp.month == now.month).toList();
    } else if (f == 'complete') {
      return list.where((a) => a.type == ActivityType.complete).toList();
    } else if (f == 'create') {
      return list.where((a) => a.type == ActivityType.create).toList();
    } else if (f == 'aiAction') {
      return list.where((a) => a.type == ActivityType.aiAction).toList();
    }
    return list;
  }

  Map<String, List<ActivityEntity>> _groupActivities(List<ActivityEntity> list) {
    final Map<String, List<ActivityEntity>> grouped = {
      'Today': [],
      'Yesterday': [],
      'Earlier This Week': [],
      'Older': [],
    };

    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final yesterdayDate = todayDate.subtract(const Duration(days: 1));
    final weekAgoDate = todayDate.subtract(const Duration(days: 7));

    for (final a in list) {
      final actDate = DateTime(a.timestamp.year, a.timestamp.month, a.timestamp.day);
      if (actDate.isAtSameMomentAs(todayDate)) {
        grouped['Today']!.add(a);
      } else if (actDate.isAtSameMomentAs(yesterdayDate)) {
        grouped['Yesterday']!.add(a);
      } else if (actDate.isAfter(weekAgoDate)) {
        grouped['Earlier This Week']!.add(a);
      } else {
        grouped['Older']!.add(a);
      }
    }

    grouped.removeWhere((key, val) => val.isEmpty);
    return grouped;
  }

  Future<void> clearHistory() async {
    final useCase = ref.read(clearActivityUseCaseProvider);
    await useCase.execute();
    await loadTimeline();
  }

  Future<void> refresh() async {
    await loadTimeline();
  }
}

final activityNotifierProvider = StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  return ActivityNotifier(ref);
});
