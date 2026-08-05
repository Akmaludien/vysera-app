import { Repository } from '../Repository.js';

/**
 * Settings Repository Abstract Interface
 */
export class SettingsRepository extends Repository {
  async getSettings() {
    throw new Error('SettingsRepository.getSettings() not implemented');
  }

  async updateSettings(settingsEntity) {
    throw new Error('SettingsRepository.updateSettings() not implemented');
  }
}
