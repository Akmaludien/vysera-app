import { UseCase } from '../UseCase.js';

/**
 * DismissNotification Business Interactor
 * Marks a pending or delivered notification as dismissed.
 */
export class DismissNotificationUseCase extends UseCase {
  constructor(notificationRepository) {
    super();
    this.notificationRepository = notificationRepository;
  }

  async execute(id) {
    return this.runSafe(async () => {
      return await this.notificationRepository.dismissNotification(id);
    });
  }
}
