import { UseCase } from '../UseCase.js';

/**
 * GetTimeline Business Interactor
 * Fetches activity timeline events scoped to a space context or global audit feed.
 */
export class GetTimelineUseCase extends UseCase {
  constructor(activityRepository) {
    super();
    this.activityRepository = activityRepository;
  }

  async execute({ spaceId = null, targetType = null, limit = 50 } = {}) {
    return this.runSafe(async () => {
      return await this.activityRepository.getActivities({ spaceId, targetType, limit });
    });
  }
}
