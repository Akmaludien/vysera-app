import { ActivityRepository } from '../domain/repositories/ActivityRepository.js';
import { ActivityEntity } from '../domain/entities/ActivityEntity.js';

export class LocalStorageActivityRepository extends ActivityRepository {
  static STORAGE_KEY = 'vysera_activities_v1';

  static DEFAULT_ACTIVITIES = [
    {
      id: 'act_seed_1',
      action: 'complete',
      targetType: 'task',
      targetId: 'task_habits_setup',
      title: 'Completed Task: Set up Daily Focus Block Routine',
      description: 'Marked habit routine task as completed',
      actor: 'Akmal',
      spaceId: 'spc_personal_life',
      metadata: { priority: 'medium' },
      targetRoute: '#/tasks',
      timestamp: new Date(Date.now() - 1800000).toISOString() // 30 min ago
    },
    {
      id: 'act_seed_2',
      action: 'create',
      targetType: 'note',
      targetId: 'note_q4_arch',
      title: 'Created Note: Vysera Web & Flutter Hybrid Architecture Blueprint',
      description: 'Added clean architecture principles document',
      actor: 'Akmal',
      spaceId: 'spc_q4_strategy',
      metadata: { isPinned: true },
      targetRoute: '#/notes',
      timestamp: new Date(Date.now() - 7200000).toISOString() // 2 hours ago
    },
    {
      id: 'act_seed_3',
      action: 'create',
      targetType: 'space',
      targetId: 'spc_q4_strategy',
      title: 'Created Space Context: Q4 Product Strategy',
      description: 'Initialized Q4 strategy workspace container',
      actor: 'Akmal',
      spaceId: 'spc_q4_strategy',
      metadata: { category: 'work' },
      targetRoute: '#/space-detail?id=spc_q4_strategy',
      timestamp: new Date(Date.now() - 86400000).toISOString() // 1 day ago
    }
  ];

  async getActivities({ spaceId = null, targetType = null, limit = 50 } = {}) {
    let list = await this._getAllActivities();

    if (spaceId) {
      list = list.filter((a) => a.spaceId === spaceId);
    }

    if (targetType) {
      list = list.filter((a) => a.targetType === targetType);
    }

    list.sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp));
    return list.slice(0, limit);
  }

  async logActivity(activityEntity) {
    const list = await this._getAllActivities();
    list.unshift(activityEntity);
    this._saveList(list);
    return activityEntity;
  }

  async _getAllActivities() {
    try {
      const raw = localStorage.getItem(LocalStorageActivityRepository.STORAGE_KEY);
      if (!raw) {
        const defaults = LocalStorageActivityRepository.DEFAULT_ACTIVITIES.map((a) => new ActivityEntity(a));
        this._saveList(defaults);
        return defaults;
      }
      const list = JSON.parse(raw);
      return list.map((item) => new ActivityEntity(item));
    } catch (err) {
      console.error('Failed to read activities from localStorage:', err);
      return [];
    }
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((a) => a.toJSON()));
      localStorage.setItem(LocalStorageActivityRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write activities to localStorage:', err);
    }
  }
}

export const localStorageActivityRepository = new LocalStorageActivityRepository();
