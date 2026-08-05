import { Entity } from '../Entity.js';

/**
 * Space Domain Entity
 * Context container for user work, personal, and study environments.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class SpaceEntity extends Entity {
  constructor({
    id = `spc_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    name = '',
    description = '',
    icon = '🚀',
    color = '#4F46E5', // Default primary token
    category = 'work', // 'work' | 'personal' | 'study'
    isFeatured = false,
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!name || name.trim().length === 0) {
      throw new Error('Space name cannot be empty.');
    }
    this.name = name.trim();
    this.description = description ? description.trim() : '';
    this.icon = icon || '🚀';
    this.color = color || '#4F46E5';
    this.category = ['work', 'personal', 'study'].includes(category) ? category : 'work';
    this.isFeatured = Boolean(isFeatured);
  }

  toJSON() {
    return {
      ...super.toJSON(),
      name: this.name,
      description: this.description,
      icon: this.icon,
      color: this.color,
      category: this.category,
      isFeatured: this.isFeatured
    };
  }
}
