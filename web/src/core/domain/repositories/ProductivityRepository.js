import { Repository } from '../Repository.js';

/**
 * Productivity Repository Abstract Interface
 */
export class ProductivityRepository extends Repository {
  async getMetricsBySpaceId(spaceId) {
    throw new Error('ProductivityRepository.getMetricsBySpaceId() not implemented');
  }

  async getGlobalMetrics() {
    throw new Error('ProductivityRepository.getGlobalMetrics() not implemented');
  }
}
