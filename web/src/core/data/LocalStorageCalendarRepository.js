import { CalendarRepository } from '../domain/repositories/CalendarRepository.js';
import { CalendarEventEntity } from '../domain/entities/CalendarEventEntity.js';

export class LocalStorageCalendarRepository extends CalendarRepository {
  static STORAGE_KEY = 'vysera_calendar_events_v1';

  static DEFAULT_EVENTS = [
    {
      id: 'event_arch_review',
      title: 'Q4 Architecture Review & Clean Layer Sync',
      description: 'Review domain interactor isolation and Flutter migration contracts.',
      spaceId: 'spc_q4_strategy',
      startTime: new Date().toISOString(),
      endTime: new Date(Date.now() + 3600000).toISOString(), // 1 hour duration
      isAllDay: false,
      location: 'Google Meet / Room A',
      color: '#4F46E5',
      associatedTaskId: 'task_mvp_clean_arch',
      associatedNoteId: 'note_q4_arch',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'event_weekly_sync',
      title: 'Weekly Product Roadmap Alignment',
      description: 'Align upcoming milestone deliverables with core team.',
      spaceId: 'spc_q4_strategy',
      startTime: new Date(Date.now() + 86400000).toISOString(), // Tomorrow
      endTime: new Date(Date.now() + 90000000).toISOString(),
      isAllDay: false,
      location: 'Virtual Conference Hub',
      color: '#10B981',
      associatedTaskId: 'task_flutter_mapping',
      associatedNoteId: null,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    }
  ];

  async getEventsBySpaceId(spaceId) {
    const list = await this._getAllEvents();
    if (!spaceId) return list;
    return list.filter((e) => e.spaceId === spaceId);
  }

  async getEventById(id) {
    const list = await this._getAllEvents();
    return list.find((e) => e.id === id) || null;
  }

  async createEvent(calendarEventEntity) {
    const list = await this._getAllEvents();
    list.unshift(calendarEventEntity);
    this._saveList(list);
    return calendarEventEntity;
  }

  async updateEvent(calendarEventEntity) {
    const list = await this._getAllEvents();
    const index = list.findIndex((e) => e.id === calendarEventEntity.id);
    if (index !== -1) {
      list[index] = calendarEventEntity;
      this._saveList(list);
    }
    return calendarEventEntity;
  }

  async deleteEvent(id) {
    let list = await this._getAllEvents();
    list = list.filter((e) => e.id !== id);
    this._saveList(list);
    return true;
  }

  async _getAllEvents() {
    try {
      const raw = localStorage.getItem(LocalStorageCalendarRepository.STORAGE_KEY);
      if (!raw) {
        const defaults = LocalStorageCalendarRepository.DEFAULT_EVENTS.map((e) => new CalendarEventEntity(e));
        this._saveList(defaults);
        return defaults;
      }
      const list = JSON.parse(raw);
      return list.map((item) => new CalendarEventEntity(item));
    } catch (err) {
      console.error('Failed to read calendar events from localStorage:', err);
      return [];
    }
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((e) => e.toJSON()));
      localStorage.setItem(LocalStorageCalendarRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write calendar events to localStorage:', err);
    }
  }
}

export const localStorageCalendarRepository = new LocalStorageCalendarRepository();
