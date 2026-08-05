import { Entity } from '../Entity.js';

/**
 * SearchResult Domain Entity
 * Unified search match result across all Vysera modules.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class SearchResultEntity extends Entity {
  constructor({
    id = `srch_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    title = '',
    snippet = '',
    type = 'note', // 'space' | 'note' | 'file' | 'task' | 'calendar' | 'ai'
    targetId = '',
    spaceId = null,
    score = 1.0,
    urlHash = '',
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!title) throw new Error('SearchResult title cannot be empty.');
    if (!targetId) throw new Error('SearchResult targetId cannot be empty.');

    this.title = title.trim();
    this.snippet = snippet ? snippet.trim() : '';
    this.type = type;
    this.targetId = targetId;
    this.spaceId = spaceId;
    this.score = Number(score) || 1.0;
    this.urlHash = urlHash || `/#/${type}s`;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      title: this.title,
      snippet: this.snippet,
      type: this.type,
      targetId: this.targetId,
      spaceId: this.spaceId,
      score: this.score,
      urlHash: this.urlHash
    };
  }
}
