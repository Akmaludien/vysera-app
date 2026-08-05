import { Entity } from '../Entity.js';

/**
 * CalendarEvent Domain Entity
 * Represents a scheduled event, meeting, or time block in Vysera.
 * Framework Agnostic - Direct 1:1 Dart Class mapping for Flutter.
 */
export class CalendarEventEntity extends Entity {
  constructor({
    id = `event_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
    title = '',
    description = '',
    spaceId = null,
    startTime = new Date().toISOString(),
    endTime = new Date(Date.now() + 3600000).toISOString(), // +1 hour
    isAllDay = false,
    location = '',
    color = '#4F46E5', // Primary brand color
    associatedTaskId = null,
    associatedNoteId = null,
    createdAt,
    updatedAt
  }) {
    super({ id, createdAt, updatedAt });
    if (!title || title.trim().length === 0) {
      throw new Error('CalendarEvent title cannot be empty.');
    }
    this.title = title.trim();
    this.description = description ? description.trim() : '';
    this.spaceId = spaceId;
    this.startTime = startTime;
    this.endTime = endTime;
    this.isAllDay = Boolean(isAllDay);
    this.location = location ? location.trim() : '';
    this.color = color || '#4F46E5';
    this.associatedTaskId = associatedTaskId;
    this.associatedNoteId = associatedNoteId;
  }

  toJSON() {
    return {
      ...super.toJSON(),
      title: this.title,
      description: this.description,
      spaceId: this.spaceId,
      startTime: this.startTime,
      endTime: this.endTime,
      isAllDay: this.isAllDay,
      location: this.location,
      color: this.color,
      associatedTaskId: this.associatedTaskId,
      associatedNoteId: this.associatedNoteId
    };
  }
}
