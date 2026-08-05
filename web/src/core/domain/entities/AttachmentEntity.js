import { Entity } from '../Entity.js';

/**
 * Attachment Domain Entity
 * Maps a file asset to a parent target entity (Task, Note, or Space Context).
 */
export class AttachmentEntity extends Entity {
  constructor({
    id = `att_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    fileId = '',
    targetType = 'space', // 'space' | 'task' | 'note'
    targetId = '',
    spaceId = null,
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!fileId) throw new Error('Attachment must reference a valid fileId.');
    if (!targetId) throw new Error('Attachment must reference a valid targetId.');

    this.fileId = fileId;
    this.targetType = ['space', 'task', 'note'].includes(targetType) ? targetType : 'space';
    this.targetId = targetId;
    this.spaceId = spaceId;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      fileId: this.fileId,
      targetType: this.targetType,
      targetId: this.targetId,
      spaceId: this.spaceId
    };
  }
}
