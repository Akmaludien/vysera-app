import { UseCase } from '../UseCase.js';

export class GetSettingsUseCase extends UseCase {
  constructor(settingsRepository) {
    super();
    this.settingsRepository = settingsRepository;
  }

  async execute() {
    return this.runSafe(async () => {
      return await this.settingsRepository.getSettings();
    });
  }
}
