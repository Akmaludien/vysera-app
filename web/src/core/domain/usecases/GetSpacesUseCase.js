import { UseCase } from '../UseCase.js';

export class GetSpacesUseCase extends UseCase {
  constructor(spaceRepository) {
    super();
    this.spaceRepository = spaceRepository;
  }

  async execute() {
    return this.runSafe(async () => {
      return await this.spaceRepository.getSpaces();
    });
  }
}
