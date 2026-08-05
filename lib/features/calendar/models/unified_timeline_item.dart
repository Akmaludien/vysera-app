/// Value object mirroring the Web MVP `UnifiedTimelineItem` contract.
///
/// A normalized chronological timeline item aggregated from Calendar Events,
/// Task Due Dates, Activity Timeline, and Notifications into a single unified
/// representation. This is a pure framework-agnostic model (no Flutter import)
/// so it stays unit-testable and portable.
enum UnifiedTimelineSourceType {
  /// A scheduled calendar event (`CalendarEventEntity`).
  calendarEvent,

  /// A task due date (`TaskEntity` with a non-null `dueDate`).
  taskDue,

  /// An activity timeline entry (`ActivityEntity`).
  activity,

  /// A scheduled notification / reminder (`NotificationEntity`).
  notification,
}

class UnifiedTimelineItem {
  final String id;
  final UnifiedTimelineSourceType sourceType;
  final String title;
  final String subtitle;

  /// Main ISO timestamp used for chronological sorting / view filtering.
  final DateTime timestamp;
  final String? spaceId;
  final String? targetRoute;

  /// ARGB integer color used for the left accent bar / indicator.
  final int colorValue;

  /// Emoji icon used for the timeline item.
  final String icon;

  /// The original domain entity (CalendarEventEntity, TaskEntity,
  /// ActivityEntity, or NotificationEntity) — never duplicated, only referenced.
  final Object? rawEntity;

  const UnifiedTimelineItem({
    required this.id,
    required this.sourceType,
    required this.title,
    this.subtitle = '',
    required this.timestamp,
    this.spaceId,
    this.targetRoute,
    this.colorValue = 0xFF4F46E5,
    this.icon = '📅',
    this.rawEntity,
  });

  String get itemType => sourceType.name;

  UnifiedTimelineItem copyWith({
    String? id,
    UnifiedTimelineSourceType? sourceType,
    String? title,
    String? subtitle,
    DateTime? timestamp,
    String? spaceId,
    String? targetRoute,
    int? colorValue,
    String? icon,
    Object? rawEntity,
  }) {
    return UnifiedTimelineItem(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      timestamp: timestamp ?? this.timestamp,
      spaceId: spaceId ?? this.spaceId,
      targetRoute: targetRoute ?? this.targetRoute,
      colorValue: colorValue ?? this.colorValue,
      icon: icon ?? this.icon,
      rawEntity: rawEntity ?? this.rawEntity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnifiedTimelineItem &&
          other.id == id &&
          other.sourceType == sourceType &&
          other.timestamp == timestamp;

  @override
  int get hashCode => Object.hash(id, sourceType, timestamp);
}
