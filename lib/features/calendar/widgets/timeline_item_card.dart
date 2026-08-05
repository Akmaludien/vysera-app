import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../../core/domain/entities/calendar_event_entity.dart';
import '../models/unified_timeline_item.dart';
import 'calendar_event_dialog.dart';

/// Renders a single unified timeline item as a card, with source-type badge,
/// accent bar, time, and tap-to-detail behavior. Reused by Agenda, Today, Day,
/// and Week views.
class TimelineItemCard extends ConsumerWidget {
  final UnifiedTimelineItem item;
  final VoidCallback? onTap;

  const TimelineItemCard({
    super.key,
    required this.item,
    this.onTap,
  });

  String get _sourceLabel {
    switch (item.sourceType) {
      case UnifiedTimelineSourceType.calendarEvent:
        return 'EVENT';
      case UnifiedTimelineSourceType.taskDue:
        return 'TASK DUE';
      case UnifiedTimelineSourceType.activity:
        return 'ACTIVITY';
      case UnifiedTimelineSourceType.notification:
        return 'REMINDER';
    }
  }

  VyseraBadgeVariant get _badgeVariant {
    switch (item.sourceType) {
      case UnifiedTimelineSourceType.calendarEvent:
        return VyseraBadgeVariant.primary;
      case UnifiedTimelineSourceType.taskDue:
        return VyseraBadgeVariant.danger;
      case UnifiedTimelineSourceType.activity:
        return VyseraBadgeVariant.success;
      case UnifiedTimelineSourceType.notification:
        return VyseraBadgeVariant.warning;
    }
  }

  IconData get _leadingIcon {
    switch (item.sourceType) {
      case UnifiedTimelineSourceType.calendarEvent:
        return Icons.event_outlined;
      case UnifiedTimelineSourceType.taskDue:
        return Icons.task_alt_outlined;
      case UnifiedTimelineSourceType.activity:
        return Icons.bolt_outlined;
      case UnifiedTimelineSourceType.notification:
        return Icons.notifications_outlined;
    }
  }

  String get _timeLabel {
    final t = item.timestamp;
    return '${_two(t.hour)}:${_two(t.minute)}';
  }

  String get _dayLabel {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final t = item.timestamp;
    return '${months[t.month - 1]} ${t.day}';
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  void _handleTap(BuildContext context, WidgetRef ref) {
    if (onTap != null) {
      onTap!();
      return;
    }
    // Default: open a contextual detail sheet based on the source entity.
    final raw = item.rawEntity;
    if (raw is CalendarEventEntity) {
      CalendarEventDetailSheet.show(context, ref, raw);
    } else {
      _showGenericDetail(context);
    }
  }

  void _showGenericDetail(BuildContext context) {
    VyseraGenericModal.show(
      context,
      title: '${item.icon} $_sourceLabel',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17.0)),
          const SizedBox(height: 8.0),
          Row(
            children: [
              const Icon(Icons.schedule, size: 16.0),
              const SizedBox(width: 6.0),
              Text(
                '$_dayLabel • $_timeLabel',
                style: const TextStyle(fontSize: 13.0, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          const VyseraDivider(),
          const SizedBox(height: 8.0),
          Text(
            item.subtitle.isEmpty ? 'No additional details.' : item.subtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return VyseraCard(
      isBento: false,
      onTap: () => _handleTap(context, ref),
      child: Row(
        children: [
          // Accent color bar from the engine (indigo / rose / emerald / purple).
          Container(
            width: 4.0,
            height: 48.0,
            decoration: BoxDecoration(
              color: Color(item.colorValue),
              borderRadius: BorderRadius.circular(2.0),
            ),
          ),
          const SizedBox(width: 12.0),
          Icon(_leadingIcon, size: 20.0, color: Color(item.colorValue)),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    VyseraBadge(label: _sourceLabel, variant: _badgeVariant),
                  ],
                ),
                const SizedBox(height: 4.0),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 13.0, color: Colors.grey.shade600),
                    const SizedBox(width: 4.0),
                    Expanded(
                      child: Text(
                        '$_dayLabel • $_timeLabel${item.subtitle.isNotEmpty ? '  ·  ${item.subtitle}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.0, color: Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8.0),
          const VyseraIconButton(
            icon: Icons.chevron_right,
            onPressed: null,
          ),
        ],
      ),
    );
  }
}
