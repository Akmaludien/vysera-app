import { UseCase } from '../UseCase.js';

export class SetActiveSpaceUseCase extends UseCase {
  constructor(spaceRepository) {
    super();
    this.spaceRepository = spaceRepository;
  }

  async execute(spaceId) {
    return this.runSafe(async () => {
      await this.spaceRepository.setActiveSpaceId(spaceId);
      return spaceId;
    });
  }
}

export class GetActiveSpaceUseCase extends UseCase {
  constructor(spaceRepository) {
    super();
    this.spaceRepository = spaceRepository;
  }

  async execute() {
    return this.runSafe(async () => {
      const spaceId = await this.spaceRepository.getActiveSpaceId();
      if (!spaceId) return null;
      return await this.spaceRepository.getSpaceById(spaceId);
    });
  }
}
