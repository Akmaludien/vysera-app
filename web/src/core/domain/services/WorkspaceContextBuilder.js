import { spaceContextManager } from '../../state/SpaceContextManager.js';
import { localStorageSpaceRepository } from '../../data/LocalStorageSpaceRepository.js';
import { GetProductivitySummaryUseCase } from '../usecases/GetProductivitySummaryUseCase.js';
import { GetTasksUseCase } from '../usecases/GetTasksUseCase.js';
import { GetNotesUseCase } from '../usecases/GetNotesUseCase.js';
import { GetFilesUseCase } from '../usecases/GetFilesUseCase.js';
import { GetCalendarTimelineUseCase } from '../usecases/GetCalendarTimelineUseCase.js';
import { GetTimelineUseCase } from '../usecases/GetTimelineUseCase.js';
import { GetPendingNotificationsUseCase } from '../usecases/GetPendingNotificationsUseCase.js';
import { localStorageProductivityRepository } from '../../data/LocalStorageProductivityRepository.js';
import { localStorageTaskRepository } from '../../data/LocalStorageTaskRepository.js';
import { localStorageNoteRepository } from '../../data/LocalStorageNoteRepository.js';
import { localStorageFileRepository } from '../../data/LocalStorageFileRepository.js';
import { localStorageActivityRepository } from '../../data/LocalStorageActivityRepository.js';
import { localStorageNotificationRepository } from '../../data/LocalStorageNotificationRepository.js';

export class WorkspaceContextBuilder {
  constructor() {
    this.spaceRepo = localStorageSpaceRepository;
    this.prodUseCase = new GetProductivitySummaryUseCase(localStorageProductivityRepository);
    this.tasksUseCase = new GetTasksUseCase(localStorageTaskRepository);
    this.notesUseCase = new GetNotesUseCase(localStorageNoteRepository);
    this.filesUseCase = new GetFilesUseCase(localStorageFileRepository);
    this.calUseCase = new GetCalendarTimelineUseCase();
    this.actUseCase = new GetTimelineUseCase(localStorageActivityRepository);
    this.notifUseCase = new GetPendingNotificationsUseCase(localStorageNotificationRepository);
  }

  /**
   * Constructs a unified workspace context snapshot for the active space
   */
  async buildSnapshot(spaceId = null) {
    let spaceObj = null;
    if (spaceId) {
      spaceObj = await this.spaceRepo.getSpaceById(spaceId);
    }
    if (!spaceObj) {
      spaceObj = spaceContextManager.activeSpace;
    }

    const targetSpaceId = spaceObj ? spaceObj.id : spaceId;
    const spaceName = spaceObj ? spaceObj.name : 'All Spaces';

    const [prodRes, tasksRes, notesRes, filesRes, calRes, actRes, notifRes] = await Promise.all([
      this.prodUseCase.execute(targetSpaceId),
      this.tasksUseCase.execute(targetSpaceId),
      this.notesUseCase.execute(targetSpaceId),
      this.filesUseCase.execute(targetSpaceId),
      this.calUseCase.execute({ spaceId: targetSpaceId, viewMode: 'today' }),
      this.actUseCase.execute({ spaceId: targetSpaceId, limit: 5 }),
      this.notifUseCase.execute(targetSpaceId)
    ]);

    return {
      spaceName: spaceName,
      spaceId: targetSpaceId,
      productivity: prodRes.isSuccess ? prodRes.value : {},
      tasks: tasksRes.isSuccess ? tasksRes.value.map((t) => ({ id: t.id, title: t.title, status: t.status, priority: t.priority })) : [],
      notes: notesRes.isSuccess ? notesRes.value.map((n) => ({ id: n.id, title: n.title, excerpt: n.content.substring(0, 80) })) : [],
      files: filesRes.isSuccess ? filesRes.value.map((f) => ({ id: f.id, name: f.name, size: f.sizeBytes })) : [],
      upcomingEvents: calRes.isSuccess ? calRes.value.slice(0, 3) : [],
      recentActivities: actRes.isSuccess ? actRes.value : [],
      pendingNotifications: notifRes.isSuccess ? notifRes.value : [],
      timestamp: new Date().toISOString()
    };
  }
}
