# Graph Report - lib  (2026-08-04)

## Corpus Check
- 247 files · ~87,581 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 4227 nodes · 5564 edges · 153 communities
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Task Data Model
- Profile Data Model
- File Data Model
- Settings Data Model
- Calendar Data Model
- Notification Data Model
- Conversation Data Model
- Activity Data Model
- Space Data Model
- Note Data Model
- Isar Query Builders
- Profile & Quick Capture Screens
- Repository Layer
- AI Network Clients
- Shared UI Components
- AI Adapters
- Plugin Providers & Registry
- AI Assistant State
- Calendar Feature State
- Files Feature State
- Builtin Plugin Definitions
- App Router & Navigation
- Modal & Overlay Widgets
- Tasks Feature State
- Hermes Core Wiring
- AI Core Providers
- Settings Feature State
- Notifications Feature State
- Plugin Executor
- Hermes Context Model
- AI Service Layer
- Hermes Engine & Gateway
- Notification & Activity Screens
- Notes Feature State
- Spaces Feature State
- Memory Providers
- App Entry & Shell
- Calendar Repository & UseCases
- Search Feature State
- Navigation & Search Widgets
- Scale Animation
- Activity Feature State
- Fade Animation
- Feedback & Quick Capture Widgets
- Space Repository & UseCases
- Memory Entry Model
- Plugin Permissions & Tools
- Plugin Registry
- App Theme
- Quick Capture State
- Hermes Tool Implementations
- Task Entity
- Empty State & Sidebar
- AI Network Providers
- Notification Repository
- Settings Repository
- Plugin Manifest Model
- Responsive Layouts
- Note Repository
- Task Repository
- Profile Feature State
- Productivity Feature State
- Workspace Context Builder
- Memory Ranker & Retriever
- Color Tokens
- Result Type & Bottom Sheet
- App Shell
- Isar Service
- Conversation Repository & AI UseCases
- Execution Plan Model
- Theme Tokens
- HermesPlugin Contract
- AI Request Model
- File Repository
- Activity Timeline Screen
- Base Entity & Execution Log
- Note Entity
- Note Screens
- Mobile Layout & Cards
- Small UI Widgets
- AI Provider & Health
- Activity Repository
- Profile Repository
- Conversation Entity
- Notification Entity
- Note Hermes Tools
- Workspace Context Tool
- AI Adapter Interfaces
- AI Response Model
- Memory Mutation UseCases
- Hermes Response Model
- Plugin Exceptions
- Hermes Planner
- AI Config Model
- LLM Gateway
- Persistent Repositories
- Memory Store
- Conversation Summarizer
- Workspace Plugin
- Plugin Execution Result
- Isar Collection Models
- AI Exceptions
- Search Repository
- Activity Entity
- File Entity
- Profile Entity
- Search Result Entity
- Settings Entity
- Space Entity
- Productivity UseCases
- Workspace Snapshot Service
- Isar Index Definitions
- Isar Collection Accessors
- Vysera Button
- Isar Notification Repo
- Isar Space Repo
- Calendar Event Entity
- Today Dashboard
- Token Usage Model
- API Key Manager
- AI Network Interceptors
- Isar File Repo
- Isar Settings Repo
- Isar Task Repo
- Border Radius Tokens
- Top App Bar
- Confirm Dialog
- Attachment Entity
- Isar Activity Repo
- Isar Calendar Repo
- Isar Conversation Repo
- Isar Note Repo
- Isar Search Repo
- Domain Entities
- Tasks Screen
- Analyze Workspace Tool
- Spacing Tokens
- Typography Tokens
- Breakpoint Tokens
- Section Card
- Builtin Plugin Barrel
- Storage Service
- Vysera Dropdown
- App Bootstrap
- Animated Card
- Hover Animation
- Delete Dialog
- Navigation Rail
- Vysera Badge
- Vysera Checkbox
- Vysera Switch
- Vysera Divider
- Embedded Isar Models

## God Nodes (most connected - your core abstractions)
1. `activeSpaceProvider` - 55 edges
2. `NoteRepository` - 13 edges
3. `BaseEntity` - 12 edges
4. `TaskRepository` - 12 edges
5. `AIResponse` - 11 edges
6. `CalendarRepository` - 11 edges
7. `MemoryStore` - 10 edges
8. `registerBuiltinPlugins` - 10 edges
9. `QuickCaptureNotifier` - 10 edges
10. `SpacesNotifier` - 10 edges

## Surprising Connections (you probably didn't know these)
- `initState` --references--> `activeSpaceProvider`  [EXTRACTED]
  features/quick_capture/widgets/quick_capture_sheet.dart → core/state/providers/app_providers.dart
- `registerBuiltinPlugins` --references--> `activityRepoProvider`  [EXTRACTED]
  core/hermes/plugins/providers/plugin_providers.dart → features/today/providers/today_dashboard_providers.dart
- `registerBuiltinPlugins` --references--> `calendarRepoProvider`  [EXTRACTED]
  core/hermes/plugins/providers/plugin_providers.dart → features/today/providers/today_dashboard_providers.dart
- `registerBuiltinPlugins` --references--> `conversationRepoProvider`  [EXTRACTED]
  core/hermes/plugins/providers/plugin_providers.dart → features/today/providers/today_dashboard_providers.dart
- `registerBuiltinPlugins` --references--> `fileRepoProvider`  [EXTRACTED]
  core/hermes/plugins/providers/plugin_providers.dart → features/today/providers/today_dashboard_providers.dart

## Import Cycles
- None detected.

## Communities (153 total, 0 thin omitted)

### Community 0 - "Task Data Model"
Cohesion: 0.01
Nodes (232): bool?, completed, createdAt, description, dueDate, fromEntity, id, isarId (+224 more)

### Community 1 - "Profile Data Model"
Cohesion: 0.01
Nodes (193): appVersion, avatarUrl, bio, createdAt, email, fromEntity, id, isarId (+185 more)

### Community 2 - "File Data Model"
Cohesion: 0.01
Nodes (191): createdAt, extension, fromEntity, id, isarId, mimeType, name, sizeBytes (+183 more)

### Community 3 - "Settings Data Model"
Cohesion: 0.01
Nodes (181): activeSpaceId, aiAutoSuggestions, autoSaveInterval, createdAt, defaultSpaceId, fromEntity, id, isarId (+173 more)

### Community 4 - "Calendar Data Model"
Cohesion: 0.01
Nodes (174): createdAt, description, endTime, fromEntity, id, isAllDay, isarId, location (+166 more)

### Community 5 - "Notification Data Model"
Cohesion: 0.01
Nodes (174): createdAt, fromEntity, id, isarId, isRead, message, priority, spaceId (+166 more)

### Community 6 - "Conversation Data Model"
Cohesion: 0.01
Nodes (165): content, createdAt, executedTool, fromEntity, id, isarId, messages, role (+157 more)

### Community 7 - "Activity Data Model"
Cohesion: 0.01
Nodes (164): createdAt, description, fromEntity, id, isarId, spaceId, targetType, timestamp (+156 more)

### Community 8 - "Space Data Model"
Cohesion: 0.01
Nodes (164): category, color, createdAt, description, fromEntity, icon, id, isarId (+156 more)

### Community 9 - "Note Data Model"
Cohesion: 0.01
Nodes (156): content, createdAt, fromEntity, id, isarId, isPinned, spaceId, tags (+148 more)

### Community 10 - "Isar Query Builders"
Cohesion: 0.02
Nodes (95): ActivityModelQueryFilter, ActivityModelQueryLinks, ActivityModelQueryObject, ActivityModelQueryProperty, ActivityModelQuerySortBy, ActivityModelQuerySortThenBy, ActivityModelQueryWhere, ActivityModelQueryWhereDistinct (+87 more)

### Community 11 - "Profile & Quick Capture Screens"
Cohesion: 0.06
Nodes (42): ConsumerStatefulWidget, ../../../core/domain/entities/space_entity.dart, AIAssistantScreen, _buildMetricTile, profileNotifierProvider, build, _buildMetricItem, ProfileScreen (+34 more)

### Community 12 - "Repository Layer"
Cohesion: 0.05
Nodes (47): ../../../core/data/local/isar/repositories/isar_activity_repository.dart, ../../../core/data/local/isar/repositories/isar_calendar_repository.dart, ../../../core/data/local/isar/repositories/isar_conversation_repository.dart, ../../../core/data/local/isar/repositories/isar_file_repository.dart, ../../../core/data/local/isar/repositories/isar_note_repository.dart, ../../../core/data/local/isar/repositories/isar_notification_repository.dart, ../../../core/data/local/isar/repositories/isar_profile_repository.dart, ../../../core/data/local/isar/repositories/isar_search_repository.dart (+39 more)

### Community 13 - "AI Network Clients"
Cohesion: 0.06
Nodes (41): ai_client_interface.dart, ../auth/api_key_manager.dart, _buildBody, checkHealth, dio, generate, keyManager, provider (+33 more)

### Community 14 - "Shared UI Components"
Cohesion: 0.04
Nodes (45): animations/animated_card.dart, animations/fade_in.dart, animations/hover_animation.dart, animations/page_transition.dart, animations/scale_in.dart, animations/slide_in.dart, dialogs/vysera_bottom_sheet.dart, dialogs/vysera_confirm_dialog.dart (+37 more)

### Community 15 - "AI Adapters"
Cohesion: 0.08
Nodes (35): ai_adapter_interface.dart, AIProvider get, generate, provider, stream, generate, provider, stream (+27 more)

### Community 16 - "Plugin Providers & Registry"
Cohesion: 0.07
Nodes (31): ../builtin/builtin_plugins.dart, fastHash, hash, PluginRegistry, build, disablePluginUseCaseProvider, enablePluginUseCaseProvider, executePluginToolUseCaseProvider (+23 more)

### Community 17 - "AI Assistant State"
Cohesion: 0.08
Nodes (34): ConsumerState, ../../../core/domain/entities/conversation_entity.dart, ../../../core/domain/usecases/ai_usecases.dart, activeConversation, AINotifier, aiNotifierProvider, AIState, askWorkspaceAssistantUseCaseProvider (+26 more)

### Community 18 - "Calendar Feature State"
Cohesion: 0.08
Nodes (33): ../../../core/domain/entities/calendar_event_entity.dart, ../../../core/domain/usecases/calendar_usecases.dart, CalendarNotifier, calendarNotifierProvider, CalendarState, copyWith, createCalendarEventUseCaseProvider, createEvent (+25 more)

### Community 19 - "Files Feature State"
Cohesion: 0.07
Nodes (33): ../../../core/domain/entities/file_entity.dart, ../../../core/domain/usecases/file_usecases.dart, copyWith, deleteFile, deleteFileUseCaseProvider, error, files, FilesNotifier (+25 more)

### Community 20 - "Builtin Plugin Definitions"
Cohesion: 0.08
Nodes (30): manifest, profileRepo, tools, calendarRepo, manifest, tools, manifest, noteRepo (+22 more)

### Community 21 - "App Router & Navigation"
Cohesion: 0.06
Nodes (33): activity, ai, AppRouter, calendar, files, noteDetail, notes, notifications (+25 more)

### Community 22 - "Modal & Overlay Widgets"
Cohesion: 0.07
Nodes (26): actions, build, child, title, VyseraGenericModal, build, child, isLoading (+18 more)

### Community 23 - "Tasks Feature State"
Cohesion: 0.08
Nodes (29): ../../../core/domain/usecases/task_usecases.dart, copyWith, createTask, createTaskUseCaseProvider, deleteTask, deleteTaskUseCaseProvider, error, isLoading (+21 more)

### Community 24 - "Hermes Core Wiring"
Cohesion: 0.07
Nodes (27): ../../ai/network/providers/ai_network_providers.dart, HermesEngine, askHermesUseCaseProvider, buildContext, builder, buildWorkspaceContextUseCaseProvider, conversationManagerProvider, createExecutionPlanUseCaseProvider (+19 more)

### Community 25 - "AI Core Providers"
Cohesion: 0.07
Nodes (26): aiConfigProvider, aiServiceProvider, cancelGenerationUseCaseProvider, config, currentAIProviderProvider, estimateTokenUseCaseProvider, generateAIResponseUseCaseProvider, isStreaming (+18 more)

### Community 26 - "Settings Feature State"
Cohesion: 0.10
Nodes (27): ../../../core/domain/entities/settings_entity.dart, ../../../core/domain/usecases/settings_usecases.dart, copyWith, error, exportWorkspace, exportWorkspaceUseCaseProvider, getSettingsUseCaseProvider, importWorkspace (+19 more)

### Community 27 - "Notifications Feature State"
Cohesion: 0.10
Nodes (25): ../../../core/domain/usecases/notification_usecases.dart, _applyFilter, copyWith, dismiss, dismissAll, dismissNotificationUseCaseProvider, error, filter (+17 more)

### Community 28 - "Plugin Executor"
Cohesion: 0.08
Nodes (23): execute, executeOrThrow, _executionLogs, _fail, _log, _missingPermissions, permissionPolicy, PluginExecutor (+15 more)

### Community 29 - "Hermes Context Model"
Cohesion: 0.08
Nodes (22): SettingsEntity, activeSpace, activeTasks, conversationHistory, HermesContext, productivitySummary, recentActivities, recentFiles (+14 more)

### Community 30 - "AI Service Layer"
Cohesion: 0.09
Nodes (22): ../adapters/ai_adapter_interface.dart, ../adapters/anthropic_adapter.dart, ../adapters/gemini_adapter.dart, ../adapters/ollama_adapter.dart, ../adapters/openai_adapter.dart, ../adapters/openrouter_adapter.dart, ai_service.dart, AIService (+14 more)

### Community 31 - "Hermes Engine & Gateway"
Cohesion: 0.09
Nodes (22): ../../ai/models/ai_request.dart, ../../ai/network/gateway/llm_gateway.dart, LLMGateway, contextBuilder, conversationManager, conversationSummarizer, executor, memoryRetriever (+14 more)

### Community 32 - "Notification & Activity Screens"
Cohesion: 0.13
Nodes (23): ConsumerWidget, ../../../core/domain/entities/notification_entity.dart, activeSpaceProvider, ActivityTimelineScreen, FilesScreen, notificationNotifierProvider, build, _buildNotificationItemTile (+15 more)

### Community 33 - "Notes Feature State"
Cohesion: 0.11
Nodes (23): ../../../core/domain/usecases/note_usecases.dart, copyWith, createNote, createNoteUseCaseProvider, deleteNote, deleteNoteUseCaseProvider, error, isLoading (+15 more)

### Community 34 - "Spaces Feature State"
Cohesion: 0.12
Nodes (23): ../../../core/domain/usecases/space_usecases.dart, copyWith, createSpace, createSpaceUseCaseProvider, deleteSpace, deleteSpaceUseCaseProvider, error, getActiveSpaceUseCaseProvider (+15 more)

### Community 35 - "Memory Providers"
Cohesion: 0.09
Nodes (22): conversationSummarizerProvider, createWorkspaceSnapshotUseCaseProvider, deleteMemoryUseCaseProvider, memoryRankerProvider, memoryRetrieverProvider, memoryStoreProvider, retrieveMemoryUseCaseProvider, saveMemoryUseCaseProvider (+14 more)

### Community 36 - "App Entry & Shell"
Cohesion: 0.09
Nodes (18): build, VyseraApp, core/router/app_router.dart, core/theme/app_theme.dart, package:flutter/material.dart, hide, show, VyseraLoadingDialog (+10 more)

### Community 37 - "Calendar Repository & UseCases"
Cohesion: 0.10
Nodes (20): IsarCalendarRepository, CalendarRepository, createEvent, deleteEvent, getEventById, getEvents, updateEvent, CreateCalendarEventUseCase (+12 more)

### Community 38 - "Search Feature State"
Cohesion: 0.10
Nodes (22): ../../../core/domain/usecases/search_usecases.dart, addRecentSearch, clearRecentSearches, copyWith, _debounceTimer, dispose, error, executeSearch (+14 more)

### Community 39 - "Navigation & Search Widgets"
Cohesion: 0.09
Nodes (20): build, currentIndex, items, onTap, VyseraBottomNav, build, controller, onChanged (+12 more)

### Community 40 - "Scale Animation"
Cohesion: 0.10
Nodes (20): Animation, AnimationController, Offset, _animation, build, child, _controller, createState (+12 more)

### Community 41 - "Activity Feature State"
Cohesion: 0.11
Nodes (21): ../../../core/domain/usecases/activity_usecases.dart, activities, ActivityNotifier, ActivityState, _applyFilter, clearActivityUseCaseProvider, clearHistory, copyWith (+13 more)

### Community 42 - "Fade Animation"
Cohesion: 0.12
Nodes (21): Curve, _animation, build, child, _controller, createState, curve, dispose (+13 more)

### Community 43 - "Feedback & Quick Capture Widgets"
Cohesion: 0.09
Nodes (18): build, message, onRetry, title, VyseraErrorState, build, onPressed, VyseraQuickCaptureFab (+10 more)

### Community 44 - "Space Repository & UseCases"
Cohesion: 0.10
Nodes (19): IsarSpaceRepository, createSpace, deleteSpace, getActiveSpace, getSpaceById, getSpaces, setActiveSpace, SpaceRepository (+11 more)

### Community 45 - "Memory Entry Model"
Cohesion: 0.10
Nodes (19): accessCount, content, copyWith, createdAt, fromJson, id, importanceScore, lastAccessed (+11 more)

### Community 46 - "Plugin Permissions & Tools"
Cohesion: 0.10
Nodes (18): builtinPluginPermissionPolicy, PluginPermissionPolicy, requiredFor, requiredPermissions, description, execute, name, parameters (+10 more)

### Community 47 - "Plugin Registry"
Cohesion: 0.10
Nodes (20): allTools, disable, dispose, enable, enabledToolNames, findTool, initialize, initializeAll (+12 more)

### Community 48 - "App Theme"
Cohesion: 0.10
Nodes (20): accentAmber, accentEmerald, accentRose, accentTeal, AppTheme, backgroundDark, backgroundLight, borderDark (+12 more)

### Community 49 - "Quick Capture State"
Cohesion: 0.12
Nodes (19): ../../calendar/providers/calendar_providers.dart, ../../../core/domain/usecases/quick_capture_usecases.dart, copyWith, createEvent, createNote, createTask, error, isLoading (+11 more)

### Community 50 - "Hermes Tool Implementations"
Cohesion: 0.11
Nodes (18): calendarRepo, CreateCalendarEventTool, description, execute, name, parameters, CreateNoteTool, CreateTaskTool (+10 more)

### Community 51 - "Task Entity"
Cohesion: 0.11
Nodes (18): completed, completedSubtasksCount, description, dueDate, fromJson, id, isCompleted, labels (+10 more)

### Community 52 - "Empty State & Sidebar"
Cohesion: 0.11
Nodes (17): IconData, build, ctaLabel, description, icon, onCtaPressed, title, VyseraEmptyState (+9 more)

### Community 53 - "AI Network Providers"
Cohesion: 0.11
Nodes (17): ../clients/anthropic_client.dart, ../clients/gemini_client.dart, ../clients/ollama_client.dart, ../clients/openai_client.dart, ../clients/openrouter_client.dart, aiDioProvider, apiKeyManagerProvider, clients (+9 more)

### Community 54 - "Notification Repository"
Cohesion: 0.12
Nodes (16): IsarNotificationRepository, dismissAllNotifications, dismissNotification, getPendingNotifications, markNotificationRead, NotificationRepository, scheduleNotification, dismissAll (+8 more)

### Community 55 - "Settings Repository"
Cohesion: 0.12
Nodes (16): IsarSettingsRepository, exportWorkspace, getSettings, importWorkspace, resetSettings, SettingsRepository, updateSettings, execute (+8 more)

### Community 56 - "Plugin Manifest Model"
Cohesion: 0.11
Nodes (16): author, copyWith, description, enabled, fromJson, id, name, permissions (+8 more)

### Community 57 - "Responsive Layouts"
Cohesion: 0.12
Nodes (15): breakpoints.dart, desktop_layout.dart, mobile_layout.dart, BentoGridLayout, build, children, body, bottomNav (+7 more)

### Community 58 - "Note Repository"
Cohesion: 0.12
Nodes (15): IsarNoteRepository, createNote, deleteNote, getNoteById, getNotes, NoteRepository, updateNote, CreateNoteUseCase (+7 more)

### Community 59 - "Task Repository"
Cohesion: 0.12
Nodes (15): IsarTaskRepository, createTask, deleteTask, getTaskById, getTasks, TaskRepository, updateTask, CreateTaskUseCase (+7 more)

### Community 60 - "Profile Feature State"
Cohesion: 0.16
Nodes (16): ../../../core/domain/entities/profile_entity.dart, ../../../core/domain/usecases/profile_usecases.dart, copyWith, error, getProfileSummaryUseCaseProvider, getProfileUseCaseProvider, isLoading, loadProfile (+8 more)

### Community 61 - "Productivity Feature State"
Cohesion: 0.17
Nodes (16): ../../../core/domain/usecases/productivity_usecases.dart, calculateWorkspaceHealthUseCaseProvider, copyWith, dashboardSummary, error, getProductivityDashboardUseCaseProvider, getWeeklyAnalyticsUseCaseProvider, isLoading (+8 more)

### Community 62 - "Workspace Context Builder"
Cohesion: 0.12
Nodes (15): activityRepo, buildContext, calendarRepo, conversationRepo, fileRepo, noteRepo, profileRepo, spaceRepo (+7 more)

### Community 63 - "Memory Ranker & Retriever"
Cohesion: 0.14
Nodes (14): calculateScore, MemoryRanker, rankMemories, MemoryRetriever, ranker, retrieveRelevantMemories, store, execute (+6 more)

### Community 64 - "Color Tokens"
Cohesion: 0.12
Nodes (16): background, border, ColorsFromAudit, error, errorContainer, mutedText, onBackground, onError (+8 more)

### Community 65 - "Result Type & Bottom Sheet"
Cohesion: 0.16
Nodes (15): E, E? get, R, VyseraBottomSheet, error, errorOrNull, Failure, isFailure (+7 more)

### Community 66 - "App Shell"
Cohesion: 0.12
Nodes (16): ../../features/notifications/providers/notification_providers.dart, ../../features/quick_capture/widgets/quick_capture_sheet.dart, ../../features/search/dialogs/global_search_dialog.dart, package:flutter/services.dart, _calculateSelectedIndex, child, currentLocation, icon (+8 more)

### Community 67 - "Isar Service"
Cohesion: 0.14
Nodes (14): init, _instance, isar, IsarService, getProfile, getProfileSummary, isar, updateProfile (+6 more)

### Community 68 - "Conversation Repository & AI UseCases"
Cohesion: 0.13
Nodes (14): IsarConversationRepository, ConversationRepository, deleteConversation, getConversationById, getConversations, saveConversation, AskWorkspaceAssistantUseCase, DeleteConversationUseCase (+6 more)

### Community 69 - "Execution Plan Model"
Cohesion: 0.12
Nodes (15): action, description, ExecutionStep, executionSteps, model, objective, params, provider (+7 more)

### Community 70 - "Theme Tokens"
Cohesion: 0.13
Nodes (14): background, border, mutedText, onBackground, onSurface, primary, primaryContainer, surface (+6 more)

### Community 71 - "HermesPlugin Contract"
Cohesion: 0.13
Nodes (14): bool get, AnalyticsPlugin, CalendarPlugin, SearchPlugin, TaskPlugin, WorkspacePlugin, dispose, enabled (+6 more)

### Community 72 - "AI Request Model"
Cohesion: 0.13
Nodes (14): AIRequest, attachments, conversationId, copyWith, fromJson, maxTokens, metadata, prompt (+6 more)

### Community 73 - "File Repository"
Cohesion: 0.14
Nodes (13): IsarFileRepository, deleteFile, FileRepository, getFileById, getFiles, saveFile, DeleteFileUseCase, execute (+5 more)

### Community 74 - "Activity Timeline Screen"
Cohesion: 0.14
Nodes (13): ../../../core/domain/entities/activity_entity.dart, ../../../core/domain/entities/search_result_entity.dart, ../../core/state/providers/app_providers.dart, activityNotifierProvider, build, _buildActivityTile, _getActivityTypeBadgeVariant, _getTargetIcon (+5 more)

### Community 75 - "Base Entity & Execution Log"
Cohesion: 0.13
Nodes (13): createdAt, id, updatedAt, duration, error, outputSummary, PluginExecutionLog, pluginId (+5 more)

### Community 76 - "Note Entity"
Cohesion: 0.13
Nodes (13): content, fromJson, isPinned, NoteEntity, spaceId, tags, title, toJson (+5 more)

### Community 77 - "Note Screens"
Cohesion: 0.18
Nodes (12): ../../../core/domain/entities/note_entity.dart, notesNotifierProvider, build, NoteDetailScreen, noteId, build, NotesListScreen, _openCreateOrEditNoteDialog (+4 more)

### Community 78 - "Mobile Layout & Cards"
Cohesion: 0.12
Nodes (13): EdgeInsetsGeometry?, body, bottomNav, build, floatingActionButton, MobileLayout, topAppBar, build (+5 more)

### Community 79 - "Small UI Widgets"
Cohesion: 0.14
Nodes (12): Color, build, color, icon, onPressed, size, tooltip, VyseraIconButton (+4 more)

### Community 80 - "AI Provider & Health"
Cohesion: 0.14
Nodes (12): AIProvider, copyWith, isAvailable, lastError, latency, provider, ProviderHealth, successfulRequests (+4 more)

### Community 81 - "Activity Repository"
Cohesion: 0.15
Nodes (12): IsarActivityRepository, ActivityRepository, clearActivityHistory, getTimeline, logActivity, ClearActivityUseCase, execute, GetTimelineUseCase (+4 more)

### Community 82 - "Profile Repository"
Cohesion: 0.15
Nodes (12): IsarProfileRepository, getProfile, getProfileSummary, ProfileRepository, updateProfile, execute, GetProfileSummaryUseCase, GetProfileUseCase (+4 more)

### Community 83 - "Conversation Entity"
Cohesion: 0.14
Nodes (13): ChatMessageEntity, content, copyWith, executedTool, fromJson, id, MessageRole, messages (+5 more)

### Community 84 - "Notification Entity"
Cohesion: 0.14
Nodes (13): copyWith, fromJson, isRead, message, NotificationPriority, NotificationStatus, NotificationType, priority (+5 more)

### Community 85 - "Note Hermes Tools"
Cohesion: 0.14
Nodes (12): description, execute, name, noteRepo, parameters, description, execute, name (+4 more)

### Community 86 - "Workspace Context Tool"
Cohesion: 0.18
Nodes (11): ../context/workspace_context_builder.dart, WorkspaceContextBuilder, contextBuilder, description, execute, name, parameters, builder (+3 more)

### Community 87 - "AI Adapter Interfaces"
Cohesion: 0.26
Nodes (13): AIAdapter, AnthropicAdapter, GeminiAdapter, OllamaAdapter, OpenAIAdapter, OpenRouterAdapter, AIResponse, AIClient (+5 more)

### Community 88 - "AI Response Model"
Cohesion: 0.15
Nodes (12): copyWith, finishReason, fromJson, latency, model, provider, rawResponse, text (+4 more)

### Community 89 - "Memory Mutation UseCases"
Cohesion: 0.15
Nodes (10): DeleteMemoryUseCase, execute, store, execute, SaveMemoryUseCase, store, execute, store (+2 more)

### Community 90 - "Hermes Response Model"
Cohesion: 0.15
Nodes (12): ExecutionPlan, executedToolLogs, executionPlan, HermesResponse, latency, model, provider, text (+4 more)

### Community 91 - "Plugin Exceptions"
Cohesion: 0.23
Nodes (12): message, PermissionDeniedException, PluginAlreadyRegisteredException, PluginDisabledException, PluginException, PluginExecutionException, pluginId, PluginNotFoundException (+4 more)

### Community 92 - "Hermes Planner"
Cohesion: 0.20
Nodes (10): ../../ai/models/ai_provider.dart, createPlan, HermesPlanner, pluginRegistry, CreateExecutionPlanUseCase, execute, planner, ../models/execution_plan.dart (+2 more)

### Community 93 - "AI Config Model"
Cohesion: 0.17
Nodes (11): ai_provider.dart, AIConfig, copyWith, defaultModel, defaultProvider, fromJson, retryCount, streamingEnabled (+3 more)

### Community 94 - "LLM Gateway"
Cohesion: 0.17
Nodes (11): ../clients/ai_client_interface.dart, clients, config, generate, _healthMap, _recordFailure, _recordSuccess, _resolveClient (+3 more)

### Community 95 - "Persistent Repositories"
Cohesion: 0.17
Nodes (11): ../local/isar/repositories/isar_activity_repository.dart, ../local/isar/repositories/isar_calendar_repository.dart, ../local/isar/repositories/isar_conversation_repository.dart, ../local/isar/repositories/isar_file_repository.dart, ../local/isar/repositories/isar_note_repository.dart, ../local/isar/repositories/isar_notification_repository.dart, ../local/isar/repositories/isar_profile_repository.dart, ../local/isar/repositories/isar_search_repository.dart (+3 more)

### Community 96 - "Memory Store"
Cohesion: 0.18
Nodes (11): clear, delete, getById, HermesMemoryStore, important, MemoryStore, recent, save (+3 more)

### Community 97 - "Conversation Summarizer"
Cohesion: 0.18
Nodes (10): ConversationSummarizer, memoryStore, shouldSummarize, summarizeAndPersist, threshold, execute, SummarizeConversationUseCase, summarizer (+2 more)

### Community 98 - "Workspace Plugin"
Cohesion: 0.17
Nodes (11): activityRepo, calendarRepo, conversationRepo, fileRepo, manifest, noteRepo, profileRepo, spaceRepo (+3 more)

### Community 99 - "Plugin Execution Result"
Cohesion: 0.17
Nodes (11): data, duration, error, errorType, PluginExecutionErrorType, PluginExecutionResult, pluginId, success (+3 more)

### Community 100 - "Isar Collection Models"
Cohesion: 0.18
Nodes (11): @collection, ActivityModel, CalendarModel, ConversationModel, FileModel, NoteModel, NotificationModel, ProfileModel (+3 more)

### Community 101 - "AI Exceptions"
Cohesion: 0.24
Nodes (10): AICancelledException, AIException, AIProviderException, AITimeoutException, code, details, message, provider (+2 more)

### Community 102 - "Search Repository"
Cohesion: 0.20
Nodes (9): IsarSearchRepository, search, SearchRepository, execute, repository, SearchUseCase, ../entities/search_result_entity.dart, ../repositories/search_repository.dart (+1 more)

### Community 103 - "Activity Entity"
Cohesion: 0.18
Nodes (10): ActivityTargetType, ActivityType, description, fromJson, spaceId, targetType, timestamp, title (+2 more)

### Community 104 - "File Entity"
Cohesion: 0.18
Nodes (10): extension, FileEntity, fromJson, mimeType, name, sizeBytes, spaceId, storagePath (+2 more)

### Community 105 - "Profile Entity"
Cohesion: 0.18
Nodes (10): appVersion, avatarUrl, bio, copyWith, email, fromJson, joinedDate, name (+2 more)

### Community 106 - "Search Result Entity"
Cohesion: 0.18
Nodes (10): id, routeUrl, score, SearchResultEntity, SearchResultType, snippet, spaceId, spaceName (+2 more)

### Community 107 - "Settings Entity"
Cohesion: 0.18
Nodes (10): aiAutoSuggestions, autoSaveInterval, copyWith, defaultSpaceId, fromJson, language, notificationsEnabled, soundEnabled (+2 more)

### Community 108 - "Space Entity"
Cohesion: 0.18
Nodes (10): category, color, description, fromJson, icon, isFeatured, name, SpaceCategory (+2 more)

### Community 109 - "Productivity UseCases"
Cohesion: 0.18
Nodes (10): activityRepo, CalculateWorkspaceHealthUseCase, conversationRepo, execute, fileRepo, GetProductivityDashboardUseCase, GetWeeklyAnalyticsUseCase, noteRepo (+2 more)

### Community 110 - "Workspace Snapshot Service"
Cohesion: 0.18
Nodes (10): activityRepo, calendarRepo, createSnapshot, fileRepo, memoryStore, noteRepo, profileRepo, settingsRepo (+2 more)

### Community 111 - "Isar Index Definitions"
Cohesion: 0.18
Nodes (11): ActivityModelByIndex, CalendarModelByIndex, ConversationModelByIndex, FileModelByIndex, NoteModelByIndex, NotificationModelByIndex, ProfileModelByIndex, SettingsModelByIndex (+3 more)

### Community 112 - "Isar Collection Accessors"
Cohesion: 0.18
Nodes (11): GetActivityModelCollection, GetCalendarModelCollection, GetConversationModelCollection, GetFileModelCollection, GetNoteModelCollection, GetNotificationModelCollection, GetProfileModelCollection, GetSettingsModelCollection (+3 more)

### Community 113 - "Vysera Button"
Cohesion: 0.18
Nodes (10): build, icon, isLoading, label, onPressed, size, variant, VyseraButton (+2 more)

### Community 114 - "Isar Notification Repo"
Cohesion: 0.20
Nodes (9): dismissAllNotifications, dismissNotification, getPendingNotifications, isar, markNotificationRead, scheduleNotification, ../../../../domain/entities/notification_entity.dart, ../../../../domain/repositories/notification_repository.dart (+1 more)

### Community 115 - "Isar Space Repo"
Cohesion: 0.20
Nodes (9): createSpace, deleteSpace, getActiveSpace, getSpaceById, getSpaces, isar, setActiveSpace, updateSpace (+1 more)

### Community 116 - "Calendar Event Entity"
Cohesion: 0.20
Nodes (9): description, endTime, fromJson, isAllDay, location, spaceId, startTime, title (+1 more)

### Community 117 - "Today Dashboard"
Cohesion: 0.31
Nodes (9): ../../../core/domain/entities/task_entity.dart, todayCalendarEventsProvider, todayFilesProvider, todayNotesProvider, todayProductivitySummaryProvider, todayTasksProvider, build, TodayDashboardScreen (+1 more)

### Community 118 - "Token Usage Model"
Cohesion: 0.22
Nodes (8): calculate, completionTokens, estimatedCost, fromJson, promptTokens, toJson, TokenUsage, totalTokens

### Community 119 - "API Key Manager"
Cohesion: 0.22
Nodes (8): APIKeyManager, _apiKeys, clearAllKeys, getAPIKey, hasKey, _ollamaEndpoint, setAPIKey, setOllamaEndpoint

### Community 120 - "AI Network Interceptors"
Cohesion: 0.25
Nodes (8): AILoggingInterceptor, AIRateLimitInterceptor, onError, onRequest, onResponse, Interceptor, package:dio/dio.dart, package:flutter/foundation.dart

### Community 121 - "Isar File Repo"
Cohesion: 0.22
Nodes (8): deleteFile, getFileById, getFiles, isar, saveFile, ../../domain/entities/file_entity.dart, ../../domain/repositories/file_repository.dart, ../models/file_model.dart

### Community 122 - "Isar Settings Repo"
Cohesion: 0.22
Nodes (8): exportWorkspace, getSettings, importWorkspace, isar, resetSettings, updateSettings, ../../../domain/repositories/settings_repository.dart, ../models/settings_model.dart

### Community 123 - "Isar Task Repo"
Cohesion: 0.22
Nodes (8): createTask, deleteTask, getTaskById, getTasks, isar, updateTask, ../../domain/repositories/task_repository.dart, ../models/task_model.dart

### Community 124 - "Border Radius Tokens"
Cohesion: 0.22
Nodes (8): BorderRadiusValues, full, lg, md, none, sm, xl, xxl

### Community 125 - "Top App Bar"
Cohesion: 0.22
Nodes (8): PreferredSizeWidget, actions, build, leading, preferredSize, title, VyseraTopAppBar, Size get

### Community 126 - "Confirm Dialog"
Cohesion: 0.22
Nodes (8): build, cancelLabel, confirmLabel, message, onConfirm, show, title, VyseraConfirmDialog

### Community 127 - "Attachment Entity"
Cohesion: 0.25
Nodes (7): base_entity.dart, fileId, fromJson, spaceId, targetId, targetType, toJson

### Community 128 - "Isar Activity Repo"
Cohesion: 0.25
Nodes (7): clearActivityHistory, getTimeline, isar, logActivity, ../../domain/entities/activity_entity.dart, ../../domain/repositories/activity_repository.dart, ../models/activity_model.dart

### Community 129 - "Isar Calendar Repo"
Cohesion: 0.25
Nodes (7): createEvent, deleteEvent, getEventById, getEvents, isar, updateEvent, ../models/calendar_model.dart

### Community 130 - "Isar Conversation Repo"
Cohesion: 0.25
Nodes (7): deleteConversation, getConversationById, getConversations, isar, saveConversation, ../fast_hash.dart, ../models/conversation_model.dart

### Community 131 - "Isar Note Repo"
Cohesion: 0.25
Nodes (7): createNote, deleteNote, getNoteById, getNotes, isar, updateNote, package:isar/isar.dart

### Community 132 - "Isar Search Repo"
Cohesion: 0.25
Nodes (7): calendarRepo, fileRepo, noteRepo, search, spaceRepo, taskRepo, ../../../../domain/entities/search_result_entity.dart

### Community 133 - "Domain Entities"
Cohesion: 0.25
Nodes (8): ActivityEntity, AttachmentEntity, BaseEntity, CalendarEventEntity, ConversationEntity, NotificationEntity, ProfileEntity, TaskEntity

### Community 134 - "Tasks Screen"
Cohesion: 0.32
Nodes (7): TaskPriority, TaskStatus, tasksNotifierProvider, build, _buildTaskCard, _openCreateOrEditTaskDialog, ../providers/tasks_providers.dart

### Community 135 - "Analyze Workspace Tool"
Cohesion: 0.25
Nodes (7): AnalyzeWorkspaceTool, description, execute, name, parameters, profileRepo, ../../domain/repositories/profile_repository.dart

### Community 136 - "Spacing Tokens"
Cohesion: 0.25
Nodes (7): containerMaxWidth, lg, md, sm, SpacingValues, unit, xl

### Community 137 - "Typography Tokens"
Cohesion: 0.25
Nodes (7): bodyLarge, displayLarge, displayMedium, headlineLarge, labelSmall, TypographySpecs, static const TextStyle

### Community 138 - "Breakpoint Tokens"
Cohesion: 0.25
Nodes (7): Breakpoints, isDesktop, isMobile, isTablet, mobileMax, tabletMax, static const double

### Community 139 - "Section Card"
Cohesion: 0.25
Nodes (7): build, child, subtitle, title, trailing, VyseraSectionCard, vysera_card.dart

### Community 140 - "Builtin Plugin Barrel"
Cohesion: 0.29
Nodes (6): analytics_plugin.dart, calendar_plugin.dart, notes_plugin.dart, search_plugin.dart, task_plugin.dart, workspace_plugin.dart

### Community 141 - "Storage Service"
Cohesion: 0.29
Nodes (6): clear, getString, init, remove, setString, StorageService

### Community 142 - "Vysera Dropdown"
Cohesion: 0.29
Nodes (6): build, items, label, onChanged, value, VyseraDropdown

### Community 143 - "App Bootstrap"
Cohesion: 0.33
Nodes (5): app.dart, core/data/local/isar/isar_service.dart, features/today/providers/today_dashboard_providers.dart, isarService, main

### Community 144 - "Animated Card"
Cohesion: 0.33
Nodes (5): hover_animation.dart, AnimatedCard, build, child, onTap

### Community 145 - "Hover Animation"
Cohesion: 0.33
Nodes (5): build, child, createState, _isHovered, scale

### Community 146 - "Delete Dialog"
Cohesion: 0.33
Nodes (5): build, itemName, onDelete, show, VyseraDeleteDialog

### Community 147 - "Navigation Rail"
Cohesion: 0.33
Nodes (5): build, destinations, onDestinationSelected, selectedIndex, VyseraNavRail

### Community 148 - "Vysera Badge"
Cohesion: 0.33
Nodes (5): build, label, variant, VyseraBadge, VyseraBadgeVariant

### Community 149 - "Vysera Checkbox"
Cohesion: 0.33
Nodes (5): build, label, onChanged, value, VyseraCheckbox

### Community 150 - "Vysera Switch"
Cohesion: 0.33
Nodes (5): build, label, onChanged, value, VyseraSwitch

### Community 151 - "Vysera Divider"
Cohesion: 0.40
Nodes (4): build, height, thickness, VyseraDivider

### Community 152 - "Embedded Isar Models"
Cohesion: 0.67
Nodes (3): @embedded, ChatMessageModel, SubtaskItemModel

## Knowledge Gaps
- **3101 isolated node(s):** `build`, `provider`, `generate`, `stream`, `provider` (+3096 more)
  These have ≤1 connection - possible missing edges or undocumented components.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `PluginRegistry` connect `Plugin Providers & Registry` to `Hermes Core Wiring`, `Hermes Planner`, `Plugin Executor`, `Plugin Registry`?**
  _High betweenness centrality (0.018) - this node is a cross-community bridge._
- **Why does `SettingsRepository` connect `Settings Repository` to `Repository Layer`, `Workspace Snapshot Service`?**
  _High betweenness centrality (0.014) - this node is a cross-community bridge._
- **Why does `NoteRepository` connect `Note Repository` to `Workspace Plugin`, `Isar Search Repo`, `Calendar Repository & UseCases`, `Repository Layer`, `Productivity UseCases`, `Workspace Snapshot Service`, `Builtin Plugin Definitions`, `Note Hermes Tools`, `Workspace Context Builder`?**
  _High betweenness centrality (0.009) - this node is a cross-community bridge._
- **What connects `build`, `provider`, `generate` to the rest of the system?**
  _3101 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Task Data Model` be split into smaller, more focused modules?**
  _Cohesion score 0.008583690987124463 - nodes in this community are weakly interconnected._
- **Should `Profile Data Model` be split into smaller, more focused modules?**
  _Cohesion score 0.010309278350515464 - nodes in this community are weakly interconnected._
- **Should `File Data Model` be split into smaller, more focused modules?**
  _Cohesion score 0.010416666666666666 - nodes in this community are weakly interconnected._