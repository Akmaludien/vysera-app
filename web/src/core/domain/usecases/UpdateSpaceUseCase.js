import { UseCase } from '../UseCase.js';
import { SpaceEntity } from '../entities/SpaceEntity.js';

export class UpdateSpaceUseCase extends UseCase {
  constructor(spaceRepository) {
    super();
    this.spaceRepository = spaceRepository;
  }

  async execute(spaceData) {
    return this.runSafe(async () => {
      const space = new SpaceEntity(spaceData);
      return await this.spaceRepository.updateSpace(space);
    });
  }
}
