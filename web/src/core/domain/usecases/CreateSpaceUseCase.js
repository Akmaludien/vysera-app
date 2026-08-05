import { UseCase } from '../UseCase.js';
import { SpaceEntity } from '../entities/SpaceEntity.js';

export class CreateSpaceUseCase extends UseCase {
  constructor(spaceRepository) {
    super();
    this.spaceRepository = spaceRepository;
  }

  async execute({ name, description, icon, color, category, isFeatured }) {
    return this.runSafe(async () => {
      const space = new SpaceEntity({ name, description, icon, color, category, isFeatured });
      return await this.spaceRepository.createSpace(space);
    });
  }
}
