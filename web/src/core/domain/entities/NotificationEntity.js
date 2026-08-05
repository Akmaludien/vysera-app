import { Entity } from '../Entity.js';

/**
 * Notification Domain Entity
 * Represents a reminder, scheduled alert, or system notification in Vysera.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter (flutter_local_notifications).
 */
export class NotificationEntity extends Entity {
  constructor({
    id = `notif_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    title = '',
    message = '',
    type = 'task_due', // 'task_due' | 'calendar_event' | 'ai_nudge' | 'system'
    priority = 'medium', // 'low' | 'medium' | 'high' | 'urgent'
    status = 'pending', // 'pending' | 'delivered' | 'dismissed'
    scheduledAt = new Date().toISOString(),
    deliveredAt = null,
    spaceId = null,
    targetId = null,
    targetRoute = '',
    metadata = {},
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!title || title.trim().length === 0) {
      throw new Error('Notification title cannot be empty.');
    }
    this.title = title.trim();
    this.message = message ? message.trim() : '';
    this.type = ['task_due', 'calendar_event', 'ai_nudge', 'system'].includes(type) ? type : 'system';
    this.priority = ['low', 'medium', 'high', 'urgent'].includes(priority) ? priority : 'medium';
    this.status = ['pending', 'delivered', 'dismissed'].includes(status) ? status : 'pending';
    this.scheduledAt = scheduledAt;
    this.deliveredAt = deliveredAt;
    this.spaceId = spaceId;
    this.targetId = targetId;
    this.targetRoute = targetRoute || `/#/${type === 'task_due' ? 'tasks' : 'today'}`;
    this.metadata = typeof metadata === 'object' && metadata !== null ? metadata : {};
  }

  get isPending() {
    return this.status === 'pending';
  }

  get isDue() {
    if (this.status !== 'pending') return false;
    return new Date(this.scheduledAt).getTime() <= Date.now();
  }

  toJSON() {
    return {
      ...super.toJSON(),
      title: this.title,
      message: this.message,
      type: this.type,
      priority: this.priority,
      status: this.status,
      scheduledAt: this.scheduledAt,
      deliveredAt: this.deliveredAt,
      spaceId: this.spaceId,
      targetId: this.targetId,
      targetRoute: this.targetRoute,
      metadata: this.metadata
    };
  }
}
