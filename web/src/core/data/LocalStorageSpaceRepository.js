import { SpaceRepository } from '../domain/repositories/SpaceRepository.js';
import { SpaceEntity } from '../domain/entities/SpaceEntity.js';

export class LocalStorageSpaceRepository extends SpaceRepository {
  static STORAGE_KEY = 'vysera_spaces_v1';
  static ACTIVE_KEY = 'vysera_active_space_id_v1';

  static DEFAULT_SPACES = [
    {
      id: 'spc_q4_strategy',
      name: 'Q4 Product Strategy',
      description: 'Main product roadmap, feature planning, and execution deliverables for Vysera Q4.',
      icon: '🎯',
      color: '#4F46E5',
      category: 'work',
      isFeatured: true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'spc_personal_life',
      name: 'Personal Well-being & Habits',
      description: 'Daily habit trackers, fitness routines, reading list, and personal goals.',
      icon: '🌿',
      color: '#0D9488',
      category: 'personal',
      isFeatured: false,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'spc_cs_thesis',
      name: 'Computer Science Research',
      description: 'Academic notes, literature review, and system architecture prototyping.',
      icon: '🎓',
      color: '#D97706',
      category: 'study',
      isFeatured: false,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    }
  ];

  async getSpaces() {
    try {
      const raw = localStorage.getItem(LocalStorageSpaceRepository.STORAGE_KEY);
      if (!raw) {
        // Initialize default seed spaces
        const defaults = LocalStorageSpaceRepository.DEFAULT_SPACES.map((s) => new SpaceEntity(s));
        this._saveList(defaults);
        this.setActiveSpaceId(defaults[0].id);
        return defaults;
      }
      const list = JSON.parse(raw);
      return list.map((item) => new SpaceEntity(item));
    } catch (err) {
      console.error('Failed to read spaces from localStorage:', err);
      return [];
    }
  }

  async getSpaceById(id) {
    const spaces = await this.getSpaces();
    return spaces.find((s) => s.id === id) || null;
  }

  async createSpace(spaceEntity) {
    const list = await this.getSpaces();
    list.unshift(spaceEntity);
    this._saveList(list);
    if (list.length === 1) {
      await this.setActiveSpaceId(spaceEntity.id);
    }
    return spaceEntity;
  }

  async updateSpace(spaceEntity) {
    let list = await this.getSpaces();
    const index = list.findIndex((s) => s.id === spaceEntity.id);
    if (index !== -1) {
      list[index] = spaceEntity;
      this._saveList(list);
    }
    return spaceEntity;
  }

  async deleteSpace(id) {
    let list = await this.getSpaces();
    list = list.filter((s) => s.id !== id);
    this._saveList(list);

    const activeId = await this.getActiveSpaceId();
    if (activeId === id) {
      const nextActive = list.length > 0 ? list[0].id : null;
      await this.setActiveSpaceId(nextActive);
    }
    return true;
  }

  async getActiveSpaceId() {
    try {
      return localStorage.getItem(LocalStorageSpaceRepository.ACTIVE_KEY);
    } catch {
      return null;
    }
  }

  async setActiveSpaceId(id) {
    try {
      if (id) {
        localStorage.setItem(LocalStorageSpaceRepository.ACTIVE_KEY, id);
      } else {
        localStorage.removeItem(LocalStorageSpaceRepository.ACTIVE_KEY);
      }
    } catch (err) {
      console.error('Failed to write active space to localStorage:', err);
    }
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((item) => item.toJSON()));
      localStorage.setItem(LocalStorageSpaceRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write spaces to localStorage:', err);
    }
  }
}

export const localStorageSpaceRepository = new LocalStorageSpaceRepository();
