import { UseCase } from '../UseCase.js';
import { Result } from '../Result.js';
import { CaptureEntity } from '../entities/CaptureEntity.js';

/**
 * Create Capture Business Interactor
 */
export class CreateCaptureUseCase extends UseCase {
  constructor(captureRepository) {
    super();
    this.captureRepository = captureRepository;
  }

  async execute({ content, type = 'note', tags = [], spaceId = null }) {
    return this.runSafe(async () => {
      const capture = new CaptureEntity({ content, type, tags, spaceId });
      return await this.captureRepository.createCapture(capture);
    });
  }
}
