import { Repository } from '../Repository.js';

/**
 * Calendar Repository Abstract Interface
 */
export class CalendarRepository extends Repository {
  async getEventsBySpaceId(spaceId) {
    throw new Error('CalendarRepository.getEventsBySpaceId() not implemented');
  }

  async getEventById(id) {
    throw new Error('CalendarRepository.getEventById() not implemented');
  }

  async createEvent(calendarEventEntity) {
    throw new Error('CalendarRepository.createEvent() not implemented');
  }

  async updateEvent(calendarEventEntity) {
    throw new Error('CalendarRepository.updateEvent() not implemented');
  }

  async deleteEvent(id) {
    throw new Error('CalendarRepository.deleteEvent() not implemented');
  }
}
