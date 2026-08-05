import { Repository } from '../Repository.js';

/**
 * Activity Repository Abstract Interface
 */
export class ActivityRepository extends Repository {
  async getActivities({ spaceId = null, targetType = null, limit = 50 } = {}) {
    throw new Error('ActivityRepository.getActivities() not implemented');
  }

  async logActivity(activityEntity) {
    throw new Error('ActivityRepository.logActivity() not implemented');
  }
}
