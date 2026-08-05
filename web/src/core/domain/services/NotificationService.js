/**
 * NotificationService Domain Service
 * Pure framework-agnostic engine filtering due alerts and prioritizing reminders.
 */
export class NotificationService {
  /**
   * Returns list of pending notifications that are due for delivery at specified time
   * @param {Array<NotificationEntity>} notifications
   * @param {Date|string} currentTime
   */
  static getDueNotifications(notifications = [], currentTime = new Date()) {
    const targetTimeMs = new Date(currentTime).getTime();

    const due = notifications.filter(
      (n) => n.status === 'pending' && new Date(n.scheduledAt).getTime() <= targetTimeMs
    );

    // Rank by priority (urgent > high > medium > low) then scheduledAt
    const priorityScoreMap = { urgent: 4, high: 3, medium: 2, low: 1 };
    due.sort((a, b) => {
      const pDiff = (priorityScoreMap[b.priority] || 0) - (priorityScoreMap[a.priority] || 0);
      if (pDiff !== 0) return pDiff;
      return new Date(a.scheduledAt) - new Date(b.scheduledAt);
    });

    return due;
  }
}
