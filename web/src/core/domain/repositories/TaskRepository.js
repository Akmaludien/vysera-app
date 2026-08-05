import { Repository } from '../Repository.js';

/**
 * Task Repository Abstract Interface
 */
export class TaskRepository extends Repository {
  async getTasksBySpaceId(spaceId) {
    throw new Error('TaskRepository.getTasksBySpaceId() not implemented');
  }

  async getTaskById(id) {
    throw new Error('TaskRepository.getTaskById() not implemented');
  }

  async createTask(taskEntity) {
    throw new Error('TaskRepository.createTask() not implemented');
  }

  async updateTask(taskEntity) {
    throw new Error('TaskRepository.updateTask() not implemented');
  }

  async deleteTask(id) {
    throw new Error('TaskRepository.deleteTask() not implemented');
  }
}
