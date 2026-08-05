import { SettingsRepository } from '../domain/repositories/SettingsRepository.js';
import { SettingsEntity } from '../domain/entities/SettingsEntity.js';

export class LocalStorageSettingsRepository extends SettingsRepository {
  static STORAGE_KEY = 'vysera_settings_v1';

  async getSettings() {
    try {
      const raw = localStorage.getItem(LocalStorageSettingsRepository.STORAGE_KEY);
      if (!raw) {
        const defaultSettings = new SettingsEntity({});
        this._save(defaultSettings);
        return defaultSettings;
      }
      const parsed = JSON.parse(raw);
      return new SettingsEntity(parsed && typeof parsed === 'object' ? parsed : {});
    } catch (err) {
      console.warn('Failed to read settings from localStorage, fallback to default:', err);
      return new SettingsEntity({});
    }
  }

  async updateSettings(settingsEntity) {
    this._save(settingsEntity);
    return settingsEntity;
  }

  _save(settingsEntity) {
    try {
      localStorage.setItem(
        LocalStorageSettingsRepository.STORAGE_KEY,
        JSON.stringify(settingsEntity.toJSON())
      );
    } catch (err) {
      console.error('Failed to write settings to localStorage:', err);
    }
  }
}

export const localStorageSettingsRepository = new LocalStorageSettingsRepository();
