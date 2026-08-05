import { Entity } from '../Entity.js';

/**
 * Capture Domain Entity
 * Represents an instantly captured thought, task, or note draft.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class CaptureEntity extends Entity {
  constructor({
    id = `cap_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    content = '',
    type = 'note', // 'note' | 'task' | 'idea'
    tags = [],
    spaceId = null,
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!content || content.trim().length === 0) {
      throw new Error('Capture content cannot be empty.');
    }
    this.content = content.trim();
    this.type = type;
    this.tags = Array.isArray(tags) ? tags : [];
    this.spaceId = spaceId;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      content: this.content,
      type: this.type,
      tags: this.tags,
      spaceId: this.spaceId
    };
  }
}
