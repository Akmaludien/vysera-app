import { UseCase } from '../UseCase.js';

export class DeleteSpaceUseCase extends UseCase {
  constructor(spaceRepository) {
    super();
    this.spaceRepository = spaceRepository;
  }

  async execute(id) {
    return this.runSafe(async () => {
      return await this.spaceRepository.deleteSpace(id);
    });
  }
}
