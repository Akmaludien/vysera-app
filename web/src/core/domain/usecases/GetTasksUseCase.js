import { UseCase } from '../UseCase.js';

export class GetTasksUseCase extends UseCase {
  constructor(taskRepository) {
    super();
    this.taskRepository = taskRepository;
  }

  async execute(spaceId) {
    return this.runSafe(async () => {
      return await this.taskRepository.getTasksBySpaceId(spaceId);
    });
  }
}
