/**
 * Base Domain Entity
 * All domain entities (Task, Note, Space, File, etc.) inherit from Entity.
 * Identity is determined by `id`, ensuring domain equality logic matches Flutter/Dart Equatable.
 */
export class Entity {
  constructor({ id, createdAt = new Date().toISOString(), updatedAt = new Date().toISOString() }) {
    if (!id) {
      throw new Error('Entity must have a unique identifier (id).');
    }
    this.id = id;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
  }

  equals(other) {
    if (!other || !(other instanceof Entity)) return false;
    return this.id === other.id;
  }

  toJSON() {
    return {
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt
    };
  }
}
