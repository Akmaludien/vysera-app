import { ProductivityRepository } from '../domain/repositories/ProductivityRepository.js';
import { ProductivityService } from '../domain/services/ProductivityService.js';
import { localStorageTaskRepository } from './LocalStorageTaskRepository.js';
import { localStorageNoteRepository } from './LocalStorageNoteRepository.js';
import { localStorageFileRepository } from './LocalStorageFileRepository.js';

export class LocalStorageProductivityRepository extends ProductivityRepository {
  constructor(
    taskRepo = localStorageTaskRepository,
    noteRepo = localStorageNoteRepository,
    fileRepo = localStorageFileRepository
  ) {
    super();
    this.taskRepo = taskRepo;
    this.noteRepo = noteRepo;
    this.fileRepo = fileRepo;
  }

  async getMetricsBySpaceId(spaceId) {
    const tasks = await this.taskRepo.getTasksBySpaceId(spaceId);
    const notes = await this.noteRepo.getNotesBySpaceId(spaceId);
    const files = await this.fileRepo.getFilesBySpaceId(spaceId);

    return ProductivityService.calculateMetrics(spaceId, tasks, notes, files);
  }

  async getGlobalMetrics() {
    const tasks = await this.taskRepo.getTasksBySpaceId(null);
    const notes = await this.noteRepo.getNotesBySpaceId(null);
    const files = await this.fileRepo.getFilesBySpaceId(null);

    return ProductivityService.calculateMetrics(null, tasks, notes, files);
  }
}

export const localStorageProductivityRepository = new LocalStorageProductivityRepository();
