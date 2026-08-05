import { Entity } from '../Entity.js';

/**
 * Activity Domain Entity
 * Represents an audit trail or timeline event across Vysera modules.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class ActivityEntity extends Entity {
  constructor({
    id = `act_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    action = 'create', // 'create' | 'update' | 'delete' | 'complete' | 'pin' | 'capture'
    targetType = 'note', // 'space' | 'note' | 'file' | 'task' | 'capture'
    targetId = '',
    title = '',
    description = '',
    actor = 'Akmal', // Default user actor
    spaceId = null,
    metadata = {},
    targetRoute = '',
    timestamp = new Date().toISOString(),
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!title || title.trim().length === 0) {
      throw new Error('Activity title cannot be empty.');
    }
    this.action = action;
    this.targetType = targetType;
    this.targetId = targetId;
    this.title = title.trim();
    this.description = description ? description.trim() : '';
    this.actor = actor || 'User';
    this.spaceId = spaceId;
    this.metadata = typeof metadata === 'object' && metadata !== null ? metadata : {};
    this.targetRoute = targetRoute || `/#/${targetType}s`;
    this.timestamp = timestamp;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      action: this.action,
      targetType: this.targetType,
      targetId: this.targetId,
      title: this.title,
      description: this.description,
      actor: this.actor,
      spaceId: this.spaceId,
      metadata: this.metadata,
      targetRoute: this.targetRoute,
      timestamp: this.timestamp
    };
  }
}
