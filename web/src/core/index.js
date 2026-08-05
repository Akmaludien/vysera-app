/**
 * Core Clean Architecture Base Contracts & Features - Barrel Export
 */
export { Result } from './domain/Result.js';
export { Entity } from './domain/Entity.js';
export { UseCase } from './domain/UseCase.js';
export { Repository } from './domain/Repository.js';

// Capture Feature Domain & Data
export { CaptureEntity } from './domain/entities/CaptureEntity.js';
export { CaptureRepository } from './domain/repositories/CaptureRepository.js';
export { CreateCaptureUseCase } from './domain/usecases/CreateCaptureUseCase.js';
export { GetCapturesUseCase } from './domain/usecases/GetCapturesUseCase.js';
export { LocalStorageCaptureRepository, localStorageCaptureRepository } from './data/LocalStorageCaptureRepository.js';

// Space Feature Domain, Data & State (M2.1)
export { SpaceEntity } from './domain/entities/SpaceEntity.js';
export { SpaceRepository } from './domain/repositories/SpaceRepository.js';
export { GetSpacesUseCase } from './domain/usecases/GetSpacesUseCase.js';
export { CreateSpaceUseCase } from './domain/usecases/CreateSpaceUseCase.js';
export { UpdateSpaceUseCase } from './domain/usecases/UpdateSpaceUseCase.js';
export { DeleteSpaceUseCase } from './domain/usecases/DeleteSpaceUseCase.js';
export { SetActiveSpaceUseCase, GetActiveSpaceUseCase } from './domain/usecases/ActiveSpaceUseCases.js';
export { LocalStorageSpaceRepository, localStorageSpaceRepository } from './data/LocalStorageSpaceRepository.js';
export { SpaceContextManager, spaceContextManager } from './state/SpaceContextManager.js';

// Files Feature Domain, Data & Services (M2.2 Foundation & UI)
export { FileEntity } from './domain/entities/FileEntity.js';
export { AttachmentEntity } from './domain/entities/AttachmentEntity.js';
export { StorageRepository } from './domain/repositories/StorageRepository.js';
export { StorageProvider } from './domain/services/StorageProvider.js';
export { PreviewService } from './domain/services/PreviewService.js';
export { LocalStorageFileRepository, localStorageFileRepository } from './data/LocalStorageFileRepository.js';
export { MockStorageProvider, mockStorageProvider } from './data/MockStorageProvider.js';
export { GetFilesUseCase } from './domain/usecases/GetFilesUseCase.js';
export { SaveFileUseCase, DeleteFileUseCase } from './domain/usecases/FileUseCases.js';

// Notes Feature Domain, Data & State (M3)
export { NoteEntity } from './domain/entities/NoteEntity.js';
export { NoteRepository } from './domain/repositories/NoteRepository.js';
export { GetNotesUseCase } from './domain/usecases/GetNotesUseCase.js';
export { CreateNoteUseCase, UpdateNoteUseCase, DeleteNoteUseCase } from './domain/usecases/NoteUseCases.js';
export { LocalStorageNoteRepository, localStorageNoteRepository } from './data/LocalStorageNoteRepository.js';
export { NoteContextManager, noteContextManager } from './state/NoteContextManager.js';

// Global Search Foundation (M3.5)
export { SearchResultEntity } from './domain/entities/SearchResultEntity.js';
export { SearchIndex, globalSearchIndex } from './domain/services/SearchIndex.js';
export { SearchService } from './domain/services/SearchService.js';
export { SearchRepository } from './domain/repositories/SearchRepository.js';
export { LocalStorageSearchRepository, localStorageSearchRepository } from './data/LocalStorageSearchRepository.js';
export { SearchUseCase } from './domain/usecases/SearchUseCase.js';
export { initGlobalSearchProviders } from './domain/services/SearchProvidersRegistration.js';

// Tasks Engine (M4)
export { TaskEntity } from './domain/entities/TaskEntity.js';
export { TaskRepository } from './domain/repositories/TaskRepository.js';
export { GetTasksUseCase } from './domain/usecases/GetTasksUseCase.js';
export { CreateTaskUseCase, UpdateTaskUseCase, DeleteTaskUseCase } from './domain/usecases/TaskUseCases.js';
export { LocalStorageTaskRepository, localStorageTaskRepository } from './data/LocalStorageTaskRepository.js';
export { TaskContextManager, taskContextManager } from './state/TaskContextManager.js';

// Productivity Analytics Engine (M4.5)
export { ProductivityMetricsEntity } from './domain/entities/ProductivityMetricsEntity.js';
export { ProductivityRepository } from './domain/repositories/ProductivityRepository.js';
export { ProductivityService } from './domain/services/ProductivityService.js';
export { LocalStorageProductivityRepository, localStorageProductivityRepository } from './data/LocalStorageProductivityRepository.js';
export { GetProductivitySummaryUseCase } from './domain/usecases/GetProductivitySummaryUseCase.js';

// Activity Timeline Engine (M4.8)
export { ActivityEntity } from './domain/entities/ActivityEntity.js';
export { ActivityRepository } from './domain/repositories/ActivityRepository.js';
export { ActivityService } from './domain/services/ActivityService.js';
export { LocalStorageActivityRepository, localStorageActivityRepository } from './data/LocalStorageActivityRepository.js';
export { LogActivityUseCase } from './domain/usecases/LogActivityUseCase.js';
export { GetTimelineUseCase } from './domain/usecases/GetTimelineUseCase.js';

// Notification & Reminder Engine (M4.9)
export { NotificationEntity } from './domain/entities/NotificationEntity.js';
export { NotificationRepository } from './domain/repositories/NotificationRepository.js';
export { NotificationService } from './domain/services/NotificationService.js';
export { LocalStorageNotificationRepository, localStorageNotificationRepository } from './data/LocalStorageNotificationRepository.js';
export { ScheduleNotificationUseCase } from './domain/usecases/ScheduleNotificationUseCase.js';
export { DismissNotificationUseCase } from './domain/usecases/DismissNotificationUseCase.js';
export { GetPendingNotificationsUseCase } from './domain/usecases/GetPendingNotificationsUseCase.js';

// Calendar Engine & Timeline Integration (M5)
export { CalendarEventEntity } from './domain/entities/CalendarEventEntity.js';
export { CalendarRepository } from './domain/repositories/CalendarRepository.js';
export { CalendarService, UnifiedTimelineItem } from './domain/services/CalendarService.js';
export { LocalStorageCalendarRepository, localStorageCalendarRepository } from './data/LocalStorageCalendarRepository.js';
export { GetCalendarTimelineUseCase } from './domain/usecases/GetCalendarTimelineUseCase.js';
export { CreateCalendarEventUseCase, UpdateCalendarEventUseCase, DeleteCalendarEventUseCase } from './domain/usecases/CalendarEventUseCases.js';
export { CalendarContextManager, calendarContextManager } from './state/CalendarContextManager.js';

// AI Workspace Intelligence Hub (M7)
export { ConversationEntity } from './domain/entities/ConversationEntity.js';
export { ConversationRepository } from './domain/repositories/ConversationRepository.js';
export { WorkspaceContextBuilder } from './domain/services/WorkspaceContextBuilder.js';
export { PromptBuilderService } from './domain/services/PromptBuilderService.js';
export { LocalStorageConversationRepository, localStorageConversationRepository } from './data/LocalStorageConversationRepository.js';
export { AskWorkspaceAssistantUseCase } from './domain/usecases/AskWorkspaceAssistantUseCase.js';
export { ConversationContextManager, conversationContextManager } from './state/ConversationContextManager.js';

// Settings & Application Preferences (M8)
export { SettingsEntity } from './domain/entities/SettingsEntity.js';
export { SettingsRepository } from './domain/repositories/SettingsRepository.js';
export { LocalStorageSettingsRepository, localStorageSettingsRepository } from './data/LocalStorageSettingsRepository.js';
export { GetSettingsUseCase } from './domain/usecases/GetSettingsUseCase.js';
export { UpdateSettingsUseCase } from './domain/usecases/UpdateSettingsUseCase.js';
export { SettingsContextManager, settingsContextManager } from './state/SettingsContextManager.js';

// Profile & Workspace Identity (M9)
export { ProfileEntity } from './domain/entities/ProfileEntity.js';
export { ProfileRepository } from './domain/repositories/ProfileRepository.js';
export { LocalStorageProfileRepository, localStorageProfileRepository } from './data/LocalStorageProfileRepository.js';
export { GetProfileSummaryUseCase } from './domain/usecases/GetProfileSummaryUseCase.js';
export { UpdateProfileUseCase } from './domain/usecases/ProfileUseCases.js';
export { ProfileContextManager, profileContextManager } from './state/ProfileContextManager.js';
