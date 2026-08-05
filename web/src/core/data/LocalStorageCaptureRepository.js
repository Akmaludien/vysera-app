import { CaptureRepository } from '../domain/repositories/CaptureRepository.js';
import { CaptureEntity } from '../domain/entities/CaptureEntity.js';

/**
 * LocalStorage Implementation of CaptureRepository
 * Fully framework-agnostic data provider.
 */
export class LocalStorageCaptureRepository extends CaptureRepository {
  static STORAGE_KEY = 'vysera_captures_v1';

  async getCaptures() {
    try {
      const raw = localStorage.getItem(LocalStorageCaptureRepository.STORAGE_KEY);
      if (!raw) return [];
      const list = JSON.parse(raw);
      return list.map((item) => new CaptureEntity(item));
    } catch (err) {
      console.error('Failed to read captures from localStorage:', err);
      return [];
    }
  }

  async createCapture(captureEntity) {
    const list = await this.getCaptures();
    list.unshift(captureEntity);
    this._saveList(list);
    return captureEntity;
  }

  async deleteCapture(id) {
    let list = await this.getCaptures();
    list = list.filter((item) => item.id !== id);
    this._saveList(list);
    return true;
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((item) => item.toJSON()));
      localStorage.setItem(LocalStorageCaptureRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write captures to localStorage:', err);
    }
  }
}

export const localStorageCaptureRepository = new LocalStorageCaptureRepository();
