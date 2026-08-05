import { Entity } from '../Entity.js';

/**
 * Task Domain Entity
 * Represents an action item, todo, or project task in Vysera.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class TaskEntity extends Entity {
  constructor({
    id = `task_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    title = '',
    description = '',
    spaceId = null,
    noteId = null,
    status = 'todo', // 'todo' | 'in_progress' | 'completed'
    priority = 'medium', // 'low' | 'medium' | 'high' | 'urgent'
    dueDate = null,
    subtasks = [],
    labels = [],
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!title || title.trim().length === 0) {
      throw new Error('Task title cannot be empty.');
    }
    this.title = title.trim();
    this.description = description ? description.trim() : '';
    this.spaceId = spaceId;
    this.noteId = noteId;
    this.status = ['todo', 'in_progress', 'completed'].includes(status) ? status : 'todo';
    this.priority = ['low', 'medium', 'high', 'urgent'].includes(priority) ? priority : 'medium';
    this.dueDate = dueDate || null;
    this.subtasks = Array.isArray(subtasks) ? subtasks : [];
    this.labels = Array.isArray(labels) ? labels : [];
  }

  get isCompleted() {
    return this.status === 'completed';
  }

  get completedSubtasksCount() {
    return this.subtasks.filter((st) => st.completed).length;
  }

  get subtaskProgressLabel() {
    if (this.subtasks.length === 0) return null;
    return `${this.completedSubtasksCount}/${this.subtasks.length}`;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      title: this.title,
      description: this.description,
      spaceId: this.spaceId,
      noteId: this.noteId,
      status: this.status,
      priority: this.priority,
      dueDate: this.dueDate,
      subtasks: this.subtasks,
      labels: this.labels
    };
  }
}
