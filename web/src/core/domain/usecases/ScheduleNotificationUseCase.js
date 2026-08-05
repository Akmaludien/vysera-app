import { UseCase } from '../UseCase.js';
import { NotificationEntity } from '../entities/NotificationEntity.js';

/**
 * ScheduleNotification Business Interactor
 * Schedules a future or immediate notification / reminder alert.
 */
export class ScheduleNotificationUseCase extends UseCase {
  constructor(notificationRepository) {
    super();
    this.notificationRepository = notificationRepository;
  }

  async execute({ title, message, type, priority, scheduledAt, spaceId, targetId, targetRoute, metadata }) {
    return this.runSafe(async () => {
      const notification = new NotificationEntity({
        title,
        message,
        type,
        priority,
        scheduledAt,
        spaceId,
        targetId,
        targetRoute,
        metadata
      });
      return await this.notificationRepository.scheduleNotification(notification);
    });
  }
}
