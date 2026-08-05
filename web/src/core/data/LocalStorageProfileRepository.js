import { ProfileRepository } from '../domain/repositories/ProfileRepository.js';
import { ProfileEntity } from '../domain/entities/ProfileEntity.js';

export class LocalStorageProfileRepository extends ProfileRepository {
  static STORAGE_KEY = 'vysera_profile_v1';

  async getProfile() {
    try {
      const raw = localStorage.getItem(LocalStorageProfileRepository.STORAGE_KEY);
      if (!raw) {
        const defaultProfile = new ProfileEntity({});
        this._save(defaultProfile);
        return defaultProfile;
      }
      const parsed = JSON.parse(raw);
      return new ProfileEntity(parsed && typeof parsed === 'object' ? parsed : {});
    } catch (err) {
      console.warn('Failed to read profile from localStorage, fallback to default:', err);
      return new ProfileEntity({});
    }
  }

  async updateProfile(profileEntity) {
    this._save(profileEntity);
    return profileEntity;
  }

  _save(profileEntity) {
    try {
      localStorage.setItem(
        LocalStorageProfileRepository.STORAGE_KEY,
        JSON.stringify(profileEntity.toJSON())
      );
    } catch (err) {
      console.error('Failed to write profile to localStorage:', err);
    }
  }
}

export const localStorageProfileRepository = new LocalStorageProfileRepository();
