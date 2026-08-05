import { UseCase } from '../UseCase.js';

/**
 * Get Files by Space ID Interactor
 * Always operates within the context of the active space.
 */
export class GetFilesUseCase extends UseCase {
  constructor(storageRepository) {
    super();
    this.storageRepository = storageRepository;
  }

  async execute(spaceId) {
    return this.runSafe(async () => {
      return await this.storageRepository.getFilesBySpaceId(spaceId);
    });
  }
}
