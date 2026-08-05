import { UseCase } from '../UseCase.js';
import { CalendarService } from '../services/CalendarService.js';
import { localStorageCalendarRepository } from '../../data/LocalStorageCalendarRepository.js';
import { localStorageTaskRepository } from '../../data/LocalStorageTaskRepository.js';
import { localStorageActivityRepository } from '../../data/LocalStorageActivityRepository.js';
import { localStorageNotificationRepository } from '../../data/LocalStorageNotificationRepository.js';

/**
 * GetCalendarTimeline Business Interactor
 * Orchestrates multi-source data (Events, Tasks, Activities, Notifications) into a unified timeline.
 */
export class GetCalendarTimelineUseCase extends UseCase {
  constructor(
    calendarRepo = localStorageCalendarRepository,
    taskRepo = localStorageTaskRepository,
    activityRepo = localStorageActivityRepository,
    notificationRepo = localStorageNotificationRepository
  ) {
    super();
    this.calendarRepo = calendarRepo;
    this.taskRepo = taskRepo;
    this.activityRepo = activityRepo;
    this.notificationRepo = notificationRepo;
  }

  async execute({ spaceId = null, viewMode = 'agenda', targetDate = new Date() } = {}) {
    return this.runSafe(async () => {
      const events = await this.calendarRepo.getEventsBySpaceId(spaceId);
      const tasks = await this.taskRepo.getTasksBySpaceId(spaceId);
      const activities = await this.activityRepo.getActivities({ spaceId });
      const notifications = await this.notificationRepo.getNotifications({ spaceId });

      return CalendarService.buildUnifiedTimeline({
        events,
        tasks,
        activities,
        notifications,
        spaceId,
        viewMode,
        targetDate
      });
    });
  }
}
