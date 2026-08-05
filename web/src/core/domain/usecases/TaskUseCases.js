import { UseCase } from '../UseCase.js';
import { TaskEntity } from '../entities/TaskEntity.js';

export class CreateTaskUseCase extends UseCase {
  constructor(taskRepository) {
    super();
    this.taskRepository = taskRepository;
  }

  async execute({ title, description, spaceId, noteId, status, priority, dueDate, subtasks, labels }) {
    return this.runSafe(async () => {
      if (!spaceId) throw new Error('Cannot create Task without an Active Space ID context.');
      const task = new TaskEntity({ title, description, spaceId, noteId, status, priority, dueDate, subtasks, labels });
      return await this.taskRepository.createTask(task);
    });
  }
}

export class UpdateTaskUseCase extends UseCase {
  constructor(taskRepository) {
    super();
    this.taskRepository = taskRepository;
  }

  async execute(taskData) {
    return this.runSafe(async () => {
      const task = new TaskEntity(taskData);
      return await this.taskRepository.updateTask(task);
    });
  }
}

export class DeleteTaskUseCase extends UseCase {
  constructor(taskRepository) {
    super();
    this.taskRepository = taskRepository;
  }

  async execute(id) {
    return this.runSafe(async () => {
      return await this.taskRepository.deleteTask(id);
    });
  }
}
