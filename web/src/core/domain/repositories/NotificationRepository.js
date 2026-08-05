import { Repository } from '../Repository.js';

/**
 * Notification Repository Abstract Interface
 */
export class NotificationRepository extends Repository {
  async getNotifications({ spaceId = null, status = null, limit = 50 } = {}) {
    throw new Error('NotificationRepository.getNotifications() not implemented');
  }

  async scheduleNotification(notificationEntity) {
    throw new Error('NotificationRepository.scheduleNotification() not implemented');
  }

  async dismissNotification(id) {
    throw new Error('NotificationRepository.dismissNotification() not implemented');
  }

  async markAsDelivered(id) {
    throw new Error('NotificationRepository.markAsDelivered() not implemented');
  }
}
