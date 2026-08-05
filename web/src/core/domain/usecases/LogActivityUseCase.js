import { UseCase } from '../UseCase.js';
import { ActivityEntity } from '../entities/ActivityEntity.js';

/**
 * LogActivity Business Interactor
 * Records a user or system timeline activity event across modules.
 */
export class LogActivityUseCase extends UseCase {
  constructor(activityRepository) {
    super();
    this.activityRepository = activityRepository;
  }

  async execute({ action, targetType, targetId, title, description, actor = 'Akmal', spaceId, metadata, targetRoute }) {
    return this.runSafe(async () => {
      const activity = new ActivityEntity({
        action,
        targetType,
        targetId,
        title,
        description,
        actor,
        spaceId,
        metadata,
        targetRoute
      });
      return await this.activityRepository.logActivity(activity);
    });
  }
}
