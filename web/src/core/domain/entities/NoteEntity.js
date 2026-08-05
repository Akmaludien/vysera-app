import { Entity } from '../Entity.js';

/**
 * Note Domain Entity
 * Represents a structured note document in Vysera.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class NoteEntity extends Entity {
  constructor({
    id = `note_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    title = '',
    content = '',
    spaceId = null,
    tags = [],
    isPinned = false,
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!title || title.trim().length === 0) {
      throw new Error('Note title cannot be empty.');
    }
    this.title = title.trim();
    this.content = content ? content.trim() : '';
    this.spaceId = spaceId;
    this.tags = Array.isArray(tags) ? tags : [];
    this.isPinned = Boolean(isPinned);
  }

  toJSON() {
    return {
      ...super.toJSON(),
      title: this.title,
      content: this.content,
      spaceId: this.spaceId,
      tags: this.tags,
      isPinned: this.isPinned
    };
  }
}
