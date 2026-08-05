import { UseCase } from '../UseCase.js';

/**
 * Get All Captures Interactor
 */
export class GetCapturesUseCase extends UseCase {
  constructor(captureRepository) {
    super();
    this.captureRepository = captureRepository;
  }

  async execute() {
    return this.runSafe(async () => {
      return await this.captureRepository.getCaptures();
    });
  }
}
