import { NotificationRepository } from '../domain/repositories/NotificationRepository.js';
import { NotificationEntity } from '../domain/entities/NotificationEntity.js';

export class LocalStorageNotificationRepository extends NotificationRepository {
  static STORAGE_KEY = 'vysera_notifications_v1';

  static DEFAULT_NOTIFICATIONS = [
    {
      id: 'notif_seed_1',
      title: '🔴 Urgent Task Due Soon',
      message: 'Task "Finalize Web MVP Clean Architecture Layering" is due tomorrow.',
      type: 'task_due',
      priority: 'urgent',
      status: 'pending',
      scheduledAt: new Date(Date.now() - 60000).toISOString(), // 1 min ago (Due!)
      spaceId: 'spc_q4_strategy',
      targetId: 'task_mvp_clean_arch',
      targetRoute: '#/tasks'
    },
    {
      id: 'notif_seed_2',
      title: '💡 AI Assistant Focus Nudge',
      message: 'You have 2 active tasks in Q4 Strategy space. Ready to start?',
      type: 'ai_nudge',
      priority: 'medium',
      status: 'pending',
      scheduledAt: new Date(Date.now() + 3600000).toISOString(), // in 1 hour
      spaceId: 'spc_q4_strategy',
      targetId: null,
      targetRoute: '#/today'
    }
  ];

  async getNotifications({ spaceId = null, status = null, limit = 50 } = {}) {
    let list = await this._getAllNotifications();

    if (spaceId) {
      list = list.filter((n) => n.spaceId === spaceId);
    }

    if (status) {
      list = list.filter((n) => n.status === status);
    }

    list.sort((a, b) => new Date(b.scheduledAt) - new Date(a.scheduledAt));
    return list.slice(0, limit);
  }

  async scheduleNotification(notificationEntity) {
    const list = await this._getAllNotifications();
    list.unshift(notificationEntity);
    this._saveList(list);
    return notificationEntity;
  }

  async dismissNotification(id) {
    const list = await this._getAllNotifications();
    const target = list.find((n) => n.id === id);
    if (target) {
      target.status = 'dismissed';
      target.updatedAt = new Date().toISOString();
      this._saveList(list);
      return target;
    }
    return null;
  }

  async markAsDelivered(id) {
    const list = await this._getAllNotifications();
    const target = list.find((n) => n.id === id);
    if (target) {
      target.status = 'delivered';
      target.deliveredAt = new Date().toISOString();
      target.updatedAt = new Date().toISOString();
      this._saveList(list);
      return target;
    }
    return null;
  }

  async _getAllNotifications() {
    try {
      const raw = localStorage.getItem(LocalStorageNotificationRepository.STORAGE_KEY);
      if (!raw) {
        const defaults = LocalStorageNotificationRepository.DEFAULT_NOTIFICATIONS.map((n) => new NotificationEntity(n));
        this._saveList(defaults);
        return defaults;
      }
      const list = JSON.parse(raw);
      return list.map((item) => new NotificationEntity(item));
    } catch (err) {
      console.error('Failed to read notifications from localStorage:', err);
      return [];
    }
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((n) => n.toJSON()));
      localStorage.setItem(LocalStorageNotificationRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write notifications to localStorage:', err);
    }
  }
}

export const localStorageNotificationRepository = new LocalStorageNotificationRepository();
