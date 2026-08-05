import { UseCase } from '../UseCase.js';
import { localStorageProductivityRepository } from '../../data/LocalStorageProductivityRepository.js';

export class GetProductivitySummaryUseCase extends UseCase {
  constructor(productivityRepository = localStorageProductivityRepository) {
    super();
    this.productivityRepository = productivityRepository;
  }

  async execute(spaceId = null) {
    return this.runSafe(async () => {
      return await this.productivityRepository.getMetricsBySpaceId(spaceId);
    });
  }
}
