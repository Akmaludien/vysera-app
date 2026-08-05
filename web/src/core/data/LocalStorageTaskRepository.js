import { TaskRepository } from '../domain/repositories/TaskRepository.js';
import { TaskEntity } from '../domain/entities/TaskEntity.js';

export class LocalStorageTaskRepository extends TaskRepository {
  static STORAGE_KEY = 'vysera_tasks_v1';

  static DEFAULT_TASKS = [
    {
      id: 'task_mvp_clean_arch',
      title: 'Finalize Web MVP Clean Architecture Layering',
      description: 'Ensure core domain interactors remain 100% framework-agnostic.',
      spaceId: 'spc_q4_strategy',
      noteId: 'note_q4_arch',
      status: 'in_progress',
      priority: 'urgent',
      dueDate: new Date(Date.now() + 86400000).toISOString().split('T')[0], // Tomorrow
      subtasks: [
        { id: 'st_1', title: 'Verify Entities & Repositories', completed: true },
        { id: 'st_2', title: 'Integrate State Managers', completed: true },
        { id: 'st_3', title: 'Run Automated Test Verification', completed: false }
      ],
      labels: ['architecture', 'p0'],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'task_flutter_mapping',
      title: 'Write Flutter Migration Mapping Document',
      description: 'Map JS ES6 domain classes to Dart Equivalent classes.',
      spaceId: 'spc_q4_strategy',
      noteId: 'note_clean_arch',
      status: 'todo',
      priority: 'high',
      dueDate: new Date(Date.now() + 172800000).toISOString().split('T')[0], // 2 days
      subtasks: [
        { id: 'st_4', title: 'Entity Equatable Mapping', completed: false },
        { id: 'st_5', title: 'fpdart Result Type Mapping', completed: false }
      ],
      labels: ['flutter', 'documentation'],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    },
    {
      id: 'task_habits_setup',
      title: 'Set up Daily Focus Block Routine',
      description: 'Establish morning & evening habit rituals.',
      spaceId: 'spc_personal_life',
      noteId: 'note_habits_journal',
      status: 'completed',
      priority: 'medium',
      dueDate: new Date().toISOString().split('T')[0],
      subtasks: [
        { id: 'st_6', title: 'Morning Mindful Planning', completed: true },
        { id: 'st_7', title: 'Evening Quick Capture Sweep', completed: true }
      ],
      labels: ['habits', 'routine'],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    }
  ];

  async getTasksBySpaceId(spaceId) {
    const list = await this._getAllTasks();
    if (!spaceId) return list;
    return list.filter((t) => t.spaceId === spaceId);
  }

  async getTaskById(id) {
    const list = await this._getAllTasks();
    return list.find((t) => t.id === id) || null;
  }

  async createTask(taskEntity) {
    const list = await this._getAllTasks();
    list.unshift(taskEntity);
    this._saveList(list);
    return taskEntity;
  }

  async updateTask(taskEntity) {
    const list = await this._getAllTasks();
    const index = list.findIndex((t) => t.id === taskEntity.id);
    if (index !== -1) {
      list[index] = taskEntity;
      this._saveList(list);
    }
    return taskEntity;
  }

  async deleteTask(id) {
    let list = await this._getAllTasks();
    list = list.filter((t) => t.id !== id);
    this._saveList(list);
    return true;
  }

  async _getAllTasks() {
    try {
      const raw = localStorage.getItem(LocalStorageTaskRepository.STORAGE_KEY);
      if (!raw) {
        const defaults = LocalStorageTaskRepository.DEFAULT_TASKS.map((t) => new TaskEntity(t));
        this._saveList(defaults);
        return defaults;
      }
      const list = JSON.parse(raw);
      return list.map((item) => new TaskEntity(item));
    } catch (err) {
      console.error('Failed to read tasks from localStorage:', err);
      return [];
    }
  }

  _saveList(list) {
    try {
      const serialized = JSON.stringify(list.map((t) => t.toJSON()));
      localStorage.setItem(LocalStorageTaskRepository.STORAGE_KEY, serialized);
    } catch (err) {
      console.error('Failed to write tasks to localStorage:', err);
    }
  }
}

export const localStorageTaskRepository = new LocalStorageTaskRepository();
