import { UseCase } from '../UseCase.js';
import { SettingsEntity } from '../entities/SettingsEntity.js';

export class UpdateSettingsUseCase extends UseCase {
  constructor(settingsRepository) {
    super();
    this.settingsRepository = settingsRepository;
  }

  async execute(settingsData) {
    return this.runSafe(async () => {
      const settings = new SettingsEntity({
        ...settingsData,
        updatedAt: new Date().toISOString()
      });
      return await this.settingsRepository.updateSettings(settings);
    });
  }
}
