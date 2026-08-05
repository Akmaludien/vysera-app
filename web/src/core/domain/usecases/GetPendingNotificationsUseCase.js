import { UseCase } from '../UseCase.js';
import { NotificationService } from '../services/NotificationService.js';

/**
 * GetPendingNotifications Business Interactor
 * Fetches pending notifications for active space or global context, filtered & ranked by NotificationService.
 */
export class GetPendingNotificationsUseCase extends UseCase {
  constructor(notificationRepository) {
    super();
    this.notificationRepository = notificationRepository;
  }

  async execute(spaceId = null) {
    return this.runSafe(async () => {
      const allPending = await this.notificationRepository.getNotifications({ spaceId, status: 'pending' });
      return NotificationService.getDueNotifications(allPending, new Date());
    });
  }
}
