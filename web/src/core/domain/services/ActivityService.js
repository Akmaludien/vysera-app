/**
 * ActivityService Domain Service
 * Pure framework-agnostic service formatting timeline events & date grouping.
 */
export class ActivityService {
  /**
   * Groups activity timeline items by relative date headers (Today, Yesterday, Earlier this week, Older)
   * @param {Array<ActivityEntity>} activities
   */
  static groupTimelineByDate(activities = []) {
    const today = new Date().toISOString().split('T')[0];
    const yesterdayDate = new Date(Date.now() - 86400000).toISOString().split('T')[0];

    const groups = {
      today: [],
      yesterday: [],
      earlierThisWeek: [],
      older: []
    };

    const sorted = [...activities].sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp));

    sorted.forEach((item) => {
      const itemDate = item.timestamp.split('T')[0];
      if (itemDate === today) {
        groups.today.push(item);
      } else if (itemDate === yesterdayDate) {
        groups.yesterday.push(item);
      } else {
        const itemTime = new Date(item.timestamp).getTime();
        const weekAgoTime = Date.now() - 7 * 86400000;
        if (itemTime > weekAgoTime) {
          groups.earlierThisWeek.push(item);
        } else {
          groups.older.push(item);
        }
      }
    });

    return groups;
  }

  /**
   * Returns human-readable relative time (e.g. "5 minutes ago", "2 hours ago", "Just now")
   */
  static formatRelativeTime(isoTimestamp) {
    if (!isoTimestamp) return '';
    const diffMs = Date.now() - new Date(isoTimestamp).getTime();
    const diffSec = Math.floor(diffMs / 1000);
    const diffMin = Math.floor(diffSec / 60);
    const diffHours = Math.floor(diffMin / 60);
    const diffDays = Math.floor(diffHours / 24);

    if (diffSec < 60) return 'Just now';
    if (diffMin < 60) return `${diffMin}m ago`;
    if (diffHours < 24) return `${diffHours}h ago`;
    if (diffDays === 1) return 'Yesterday';
    return `${diffDays}d ago`;
  }
}
