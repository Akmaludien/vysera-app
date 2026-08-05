import { Entity } from '../Entity.js';

/**
 * File Domain Entity
 * Represents a file metadata asset in Vysera.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class FileEntity extends Entity {
  constructor({
    id = `file_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    name = '',
    sizeBytes = 0,
    mimeType = 'application/octet-stream',
    extension = null,
    url = '',
    spaceId = null,
    tags = [],
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!name || name.trim().length === 0) {
      throw new Error('File name cannot be empty.');
    }
    this.name = name.trim();
    this.sizeBytes = Number(sizeBytes) || 0;
    this.mimeType = mimeType || 'application/octet-stream';
    this.extension = extension || (this.name.includes('.') ? this.name.split('.').pop().toLowerCase() : 'bin');
    this.url = url || '';
    this.spaceId = spaceId;
    this.tags = Array.isArray(tags) ? tags : [];
  }

  get isImage() {
    return this.mimeType.startsWith('image/') || ['png', 'jpg', 'jpeg', 'gif', 'svg', 'webp'].includes(this.extension);
  }

  get isPdf() {
    return this.mimeType === 'application/pdf' || this.extension === 'pdf';
  }

  get isText() {
    return this.mimeType.startsWith('text/') || ['txt', 'md', 'json', 'yaml', 'csv'].includes(this.extension);
  }

  toJSON() {
    return {
      ...super.toJSON(),
      name: this.name,
      sizeBytes: this.sizeBytes,
      mimeType: this.mimeType,
      extension: this.extension,
      url: this.url,
      spaceId: this.spaceId,
      tags: this.tags
    };
  }
}
