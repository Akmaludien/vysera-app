import { UseCase } from '../UseCase.js';
import { CalendarEventEntity } from '../entities/CalendarEventEntity.js';

export class CreateCalendarEventUseCase extends UseCase {
  constructor(calendarRepository) {
    super();
    this.calendarRepository = calendarRepository;
  }

  async execute({ title, description, spaceId, startTime, endTime, isAllDay, location, color, associatedTaskId, associatedNoteId }) {
    return this.runSafe(async () => {
      const event = new CalendarEventEntity({
        title,
        description,
        spaceId,
        startTime,
        endTime,
        isAllDay,
        location,
        color,
        associatedTaskId,
        associatedNoteId
      });
      return await this.calendarRepository.createEvent(event);
    });
  }
}

export class UpdateCalendarEventUseCase extends UseCase {
  constructor(calendarRepository) {
    super();
    this.calendarRepository = calendarRepository;
  }

  async execute(eventData) {
    return this.runSafe(async () => {
      const event = new CalendarEventEntity(eventData);
      return await this.calendarRepository.updateEvent(event);
    });
  }
}

export class DeleteCalendarEventUseCase extends UseCase {
  constructor(calendarRepository) {
    super();
    this.calendarRepository = calendarRepository;
  }

  async execute(id) {
    return this.runSafe(async () => {
      return await this.calendarRepository.deleteEvent(id);
    });
  }
}
