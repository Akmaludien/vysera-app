/**
 * UnifiedTimelineItem Value Object
 * Normalized chronological timeline item aggregated from Calendar, Tasks, Activity, and Notifications.
 */
export class UnifiedTimelineItem {
  constructor({
    id,
    sourceType, // 'calendar_event' | 'task_due' | 'activity' | 'notification'
    title,
    subtitle,
    timestamp, // Main ISO timestamp for sorting
    spaceId,
    targetRoute,
    color = '#4F46E5',
    icon = '📅',
    rawEntity = null
  }) {
    this.id = id;
    this.sourceType = sourceType;
    this.title = title;
    this.subtitle = subtitle;
    this.timestamp = timestamp;
    this.spaceId = spaceId;
    this.targetRoute = targetRoute;
    this.color = color;
    this.icon = icon;
    this.rawEntity = rawEntity;
  }
}

/**
 * CalendarService Domain Orchestration Engine
 * Pure framework-agnostic engine combining Calendar Events, Tasks Due, Activity Timeline,
 * and Notifications into a single unified timeline representation.
 */
export class CalendarService {
  /**
   * Aggregates and merges multi-source domain items into a unified timeline
   * @param {Object} params
   * @param {Array<CalendarEventEntity>} params.events
   * @param {Array<TaskEntity>} params.tasks
   * @param {Array<ActivityEntity>} params.activities
   * @param {Array<NotificationEntity>} params.notifications
   * @param {string|null} params.spaceId
   * @param {string} params.viewMode - 'day' | 'week' | 'month' | 'agenda' | 'today'
   * @param {Date|string} params.targetDate
   */
  static buildUnifiedTimeline({
    events = [],
    tasks = [],
    activities = [],
    notifications = [],
    spaceId = null,
    viewMode = 'agenda',
    targetDate = new Date()
  }) {
    const unified = [];

    // Filter by Active Space Context if specified
    const filteredEvents = spaceId ? events.filter((e) => e.spaceId === spaceId) : events;
    const filteredTasks = spaceId ? tasks.filter((t) => t.spaceId === spaceId) : tasks;
    const filteredActivities = spaceId ? activities.filter((a) => a.spaceId === spaceId) : activities;
    const filteredNotifs = spaceId ? notifications.filter((n) => n.spaceId === spaceId) : notifications;

    // 1. Map Calendar Events
    filteredEvents.forEach((e) => {
      unified.push(
        new UnifiedTimelineItem({
          id: `timeline_event_${e.id}`,
          sourceType: 'calendar_event',
          title: e.title,
          subtitle: e.location ? `📍 ${e.location} • ${e.description}` : e.description,
          timestamp: e.startTime,
          spaceId: e.spaceId,
          targetRoute: `#/calendar`,
          color: e.color || '#4F46E5',
          icon: '📅',
          rawEntity: e
        })
      );
    });

    // 2. Map Tasks Due Dates
    filteredTasks.forEach((t) => {
      if (t.dueDate) {
        // Due Date at 09:00 AM ISO
        const dueTimestamp = `${t.dueDate}T09:00:00.000Z`;
        const priorityColorMap = { urgent: '#E11D48', high: '#F59E0B', medium: '#4F46E5', low: '#64748B' };

        unified.push(
          new UnifiedTimelineItem({
            id: `timeline_task_${t.id}`,
            sourceType: 'task_due',
            title: `Task Due: ${t.title}`,
            subtitle: `Status: ${t.status.toUpperCase()} • Priority: ${t.priority.toUpperCase()}`,
            timestamp: dueTimestamp,
            spaceId: t.spaceId,
            targetRoute: `#/tasks`,
            color: priorityColorMap[t.priority] || '#4F46E5',
            icon: '✅',
            rawEntity: t
          })
        );
      }
    });

    // 3. Map Activity Timeline Events
    filteredActivities.forEach((a) => {
      unified.push(
        new UnifiedTimelineItem({
          id: `timeline_act_${a.id}`,
          sourceType: 'activity',
          title: a.title,
          subtitle: `Activity by ${a.actor} • ${a.description}`,
          timestamp: a.timestamp,
          spaceId: a.spaceId,
          targetRoute: a.targetRoute,
          color: '#10B981', // Emerald green
          icon: '⚡',
          rawEntity: a
        })
      );
    });

    // 4. Map Scheduled Notifications & Reminders
    filteredNotifs.forEach((n) => {
      unified.push(
        new UnifiedTimelineItem({
          id: `timeline_notif_${n.id}`,
          sourceType: 'notification',
          title: n.title,
          subtitle: `Alert • ${n.message}`,
          timestamp: n.scheduledAt,
          spaceId: n.spaceId,
          targetRoute: n.targetRoute,
          color: '#8B5CF6', // Purple
          icon: '🔔',
          rawEntity: n
        })
      );
    });

    // Sort chronologically (oldest to newest or newest depending on view)
    unified.sort((a, b) => new Date(a.timestamp) - new Date(b.timestamp));

    // Filter by Date Range based on viewMode
    return CalendarService.filterByViewMode(unified, viewMode, targetDate);
  }

  /**
   * Filters timeline items based on view mode range
   */
  static filterByViewMode(items, viewMode, targetDate = new Date()) {
    const d = new Date(targetDate);
    const dateStr = d.toISOString().split('T')[0];

    if (viewMode === 'today' || viewMode === 'day') {
      return items.filter((item) => item.timestamp.startsWith(dateStr));
    }

    if (viewMode === 'week') {
      const startOfWeek = new Date(d);
      startOfWeek.setDate(d.getDate() - d.getDay()); // Sunday
      const endOfWeek = new Date(startOfWeek);
      endOfWeek.setDate(startOfWeek.getDate() + 6); // Saturday

      const startMs = new Date(startOfWeek.toISOString().split('T')[0] + 'T00:00:00.000Z').getTime();
      const endMs = new Date(endOfWeek.toISOString().split('T')[0] + 'T23:59:59.999Z').getTime();

      return items.filter((item) => {
        const itemMs = new Date(item.timestamp).getTime();
        return itemMs >= startMs && itemMs <= endMs;
      });
    }

    if (viewMode === 'month') {
      const monthPrefix = dateStr.substring(0, 7); // "YYYY-MM"
      return items.filter((item) => item.timestamp.startsWith(monthPrefix));
    }

    // Default 'agenda' returns all upcoming/recent items
    return items;
  }
}
