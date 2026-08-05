import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/notification_entity.dart';
import '../../../core/domain/usecases/notification_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';

final getPendingNotificationsUseCaseProvider = Provider((ref) => GetPendingNotificationsUseCase(ref.watch(notificationRepoProvider)));
final scheduleNotificationUseCaseProvider = Provider((ref) => ScheduleNotificationUseCase(ref.watch(notificationRepoProvider)));
final dismissNotificationUseCaseProvider = Provider((ref) => DismissNotificationUseCase(ref.watch(notificationRepoProvider)));
final markNotificationReadUseCaseProvider = Provider((ref) => MarkNotificationReadUseCase(ref.watch(notificationRepoProvider)));

class NotificationState {
  final List<NotificationEntity> notifications;
  final List<NotificationEntity> filteredNotifications;
  final int unreadCount;
  final String filter; // 'all' | 'unread' | 'urgent' | 'taskDue' | 'calendarEvent' | 'aiSuggestion' | 'system'
  final NotificationEntity? selectedNotification;
  final bool isLoading;
  final String? error;

  const NotificationState({
    this.notifications = const [],
    this.filteredNotifications = const [],
    this.unreadCount = 0,
    this.filter = 'all',
    this.selectedNotification,
    this.isLoading = false,
    this.error,
  });

  NotificationState copyWith({
    List<NotificationEntity>? notifications,
    List<NotificationEntity>? filteredNotifications,
    int? unreadCount,
    String? filter,
    NotificationEntity? selectedNotification,
    bool clearSelected = false,
    bool? isLoading,
    String? error,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      filteredNotifications: filteredNotifications ?? this.filteredNotifications,
      unreadCount: unreadCount ?? this.unreadCount,
      filter: filter ?? this.filter,
      selectedNotification: clearSelected ? null : (selectedNotification ?? this.selectedNotification),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final Ref ref;

  NotificationNotifier(this.ref) : super(const NotificationState()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final useCase = ref.read(getPendingNotificationsUseCaseProvider);

    final res = await useCase.execute(spaceId: activeSpace?.id);

    if (res.isSuccess) {
      final list = res.valueOrNull ?? [];
      final unread = list.where((n) => !n.isRead).length;
      final filtered = _applyFilter(list, state.filter);

      state = state.copyWith(
        notifications: list,
        filteredNotifications: filtered,
        unreadCount: unread,
        selectedNotification: filtered.isNotEmpty ? filtered.first : null,
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  void setFilter(String newFilter) {
    final filtered = _applyFilter(state.notifications, newFilter);
    state = state.copyWith(
      filter: newFilter,
      filteredNotifications: filtered,
      selectedNotification: filtered.isNotEmpty ? filtered.first : null,
    );
  }

  void selectNotification(NotificationEntity notif) {
    state = state.copyWith(selectedNotification: notif);
  }

  List<NotificationEntity> _applyFilter(List<NotificationEntity> list, String f) {
    if (f == 'unread') {
      return list.where((n) => !n.isRead).toList();
    } else if (f == 'urgent') {
      return list.where((n) => n.priority == NotificationPriority.urgent || n.priority == NotificationPriority.high).toList();
    } else if (f == 'taskDue') {
      return list.where((n) => n.type == NotificationType.taskDue).toList();
    } else if (f == 'calendarEvent') {
      return list.where((n) => n.type == NotificationType.calendarEvent).toList();
    } else if (f == 'aiSuggestion') {
      return list.where((n) => n.type == NotificationType.aiSuggestion).toList();
    } else if (f == 'system') {
      return list.where((n) => n.type == NotificationType.system).toList();
    }
    return list;
  }

  Future<void> markRead(String id) async {
    final useCase = ref.read(markNotificationReadUseCaseProvider);
    final res = await useCase.execute(id);
    if (res.isSuccess) {
      await loadNotifications();
    }
  }

  Future<void> dismiss(String id) async {
    final useCase = ref.read(dismissNotificationUseCaseProvider);
    final res = await useCase.execute(id);
    if (res.isSuccess) {
      await loadNotifications();
    }
  }

  Future<void> dismissAll() async {
    final repo = ref.read(notificationRepoProvider);
    await repo.dismissAllNotifications();
    await loadNotifications();
  }

  Future<void> refresh() async {
    await loadNotifications();
  }
}

final notificationNotifierProvider = StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(ref);
});
