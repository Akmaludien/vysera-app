# Graph Report - lib  (2026-08-06)

## Corpus Check
- Large corpus: 517 files · ~150,711 words. Semantic extraction will be expensive (many Claude tokens). Consider running on a subfolder.

## Summary
- 7103 nodes · 9664 edges · 273 communities (271 shown, 2 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Task Data Models
- Profile Data Models
- File Data Models
- Settings Data Models
- Calendar Data Models
- Notification Data Models
- Conversation Data Models
- Activity Data Models
- Space Data Models
- Note Data Models
- Isar Query Builders
- Calendar UI & Timeline
- AI Workspace Context
- Isar Service & Conversations
- API Key Management
- Plugin Settings UI
- Isar Repositories
- Built-in Plugins
- Task Detail Screen
- File & Activity Use Cases
- Knowledge Graph Exceptions
- Plugin Runtime Providers
- Settings Providers
- Shared Widgets & Animations
- HTTP MCP Transport
- App Entry & Plugin Executor
- Notification Center UI
- Prompt Templates & Backlinks
- Streaming Chat Bubble
- MCP Hermes Tools
- Agent Coordinator & Executor
- Settings Use Cases
- Calendar Providers
- Task Use Cases & Providers
- Agent Response Models
- MCP Providers & Use Cases
- AI Adapter Interface
- File Detail Screen
- App Router
- Animation Widgets
- Plugin Enable/Disable Use Cases
- Agent Implementations
- Plugin Runtime & Builtin
- Theme & Dialogs
- Agent Loop & Workflow Providers
- Background Executor & Workflows
- Conflict Resolution & Consensus
- Plugin Factory Contracts
- Profile Repository
- AI Assistant Providers
- Plugin Manifest Model
- Settings & Hermes Context
- Agent Loop Engine
- Chat UI & Workspace Assistant
- Knowledge Graph Builder
- Space Repository Contract
- MCP Client
- Activity Repository & KG
- Vysera Button Widget
- Agent Descriptors & Enums
- AI Provider Adapter Contract
- Space Entity
- AI Provider Config
- Echo Plugin
- Fade Animation
- Task Repository
- Knowledge Graph Service
- MCP Service
- AI Provider Config & Settings
- Notification Use Cases
- Task Queue
- Settings Core Providers
- Agent Coordinator
- Activity Timeline Screen
- Search Use Cases & Providers
- Space Use Cases & Providers
- MCP Server Registry
- MCP Session & Tools
- Workflow Run Model
- Workflow Runtime
- AI Service
- Calendar Repository
- Activity Entity
- Note Detail Screen
- Hermes Memory Providers
- Settings Models
- AI Provider Adapters
- Multi-Agent Collaboration
- Quick Capture Sheet
- AI Tool Contract
- Search Repository
- Plugin Registry
- Language Settings Model
- MCP Session Manager
- LLM Gateway & Clients
- Activity Providers
- Knowledge Node Model
- Knowledge Query Engine
- MCP Server Definition
- Memory Entry Model
- Workflow Definition
- Settings Repository
- App Theme Accents
- Application Settings Use Cases
- Quick Capture Use Cases
- Multi-Agent Coordinator
- AI Core Providers
- Isar Settings Repository
- Task Entity
- MCP Exceptions
- Workflow Checkpoint
- Workflow Builder
- Rule Trigger Service
- Notes Providers
- Theme Settings Model
- File Tag Chip
- Space Repository
- Knowledge Graph Model
- Domain Notifiers
- Agent Message Bus
- Plugin Registry Metadata
- In-Memory Settings Storage
- Base & Attachment Entities
- AI Network Clients
- Notification Repository
- File Preview Engine
- Profile Use Cases & Providers
- Knowledge Graph Use Cases
- MCP Message Model
- MCP Plugin Factory
- Agent Task Model
- Workflow Step Definition
- Plugin Lifecycle State
- AI Provider Config Model
- Theme Colors
- AI Provider Settings Dialog
- Responsive Layouts
- Note Repository
- AI Assistant Screen
- Productivity Use Cases
- MCP Session Model
- MCP Plugin Adapter
- Workflow Status Models
- Workflow Task Model
- Workflow Persistence
- App Settings Mapper
- Vysera Bottom Sheet
- Unified Timeline Item
- Calendar View Scaffold
- Isar Calendar Repository
- Conversation Repository
- Knowledge Dependency Model
- Knowledge Relationship Model
- Execution Plan Model
- Background Executor
- Plugin Lifecycle Manager
- Backlink Indexer
- Settings Service Impl
- Note Editor View
- App Shell & Navigation
- Search Field Widget
- IPC Event Bus
- File Repository
- Knowledge Graph & Relationships
- Knowledge Path Model
- MCP Prompt Model
- Settings Validator
- AI Workspace Assistant Engine
- AI Request Model
- Activity Repository
- Conversation Entity
- Notification Entity
- Agent Registry
- AI Assistant View
- App Shell & Automation
- Local Backup Restore
- Semantic Search Engine
- Global Search Dialog
- Vysera Card
- BYO Key Input
- AI Adapter Implementations
- AI Provider Adapter Models
- MCP Resource Model
- Local Database Service
- Backup Manifest Model
- Slide-in Animation
- Provider Health Model
- Persistent Repositories
- Memory Retriever
- Memory Store
- Conversation Summarizer
- Hermes Response Model
- Agent Message Model
- Plugin Execution Result
- Retry Policy
- Prompt Templates Engine
- Settings Update Use Cases
- Settings Tile Widget
- Isar Collection Models
- AI Exceptions
- Profile Entity
- Search Result Entity
- Settings Entity
- Workspace Snapshot Service
- Plugin Execution Log
- AI Assistant State & Providers
- Workflow State Machine
- Isar Model Indexes
- File Explorer List Tile
- Accent Color Model
- MCP Capabilities
- Calendar Event Entity
- Note Entity
- Performance Profiler
- Vysera Sidebar
- Hermes Agent Base
- Token Usage Model
- Settings Screen
- Dependency Analyzer
- Memory Ranker
- Memory Use Cases
- Parallel Executor
- Workflow Use Cases
- Plugin Capability Model
- Border Radius Tokens
- Backup Restore Card
- Vysera Top App Bar
- Confirm Dialog Widget
- Plugin Contract
- Plugin Context
- Document Parser Engine
- Settings Validation Result
- Spacing Tokens
- Typography Tokens
- Note List Screen
- Focus Mode Dialog
- Today Summary Providers
- Hover Animation
- Responsive Breakpoints
- Builtin Plugin Definitions
- MCP Tool Model
- Conversation Manager
- Hermes Context Panel
- Plugin Management Tile
- Storage Service
- Focus Mode Providers
- Habit Tracker Providers
- Habit Tracker Screen
- Mobile Layout
- Vysera Dropdown
- Search Use Cases
- Knowledge Path Use Cases
- Tool Execution Use Cases
- Plugin Tool Model
- Automation Rule Tile
- Skeleton Loader
- App Shell Scaffold
- Skeleton Loader Variants
- Desktop Layout
- Vysera Avatar
- Vysera Badge
- Vysera Checkbox
- Vysera Chip
- App Root Widget
- Knowledge Graph Build Use Cases
- File Attachment AI Service
- Theme Token Exports
- Hermes Provider Wiring
- Plugin Permissions
- Plugin Permissions Variant
- Embedded Chat Models
- Auto Tagging Engine
- AI Assistant Provider Wiring

## God Nodes (most connected - your core abstractions)
1. `activeSpaceProvider` - 60 edges
2. `calendarNotifierProvider` - 19 edges
3. `NoteRepository` - 14 edges
4. `tasksNotifierProvider` - 14 edges
5. `TaskRepository` - 13 edges
6. `MemoryStore` - 13 edges
7. `SettingsService` - 13 edges
8. `settingsNotifierProvider` - 13 edges
9. `BaseEntity` - 12 edges
10. `CalendarRepository` - 12 edges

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

## Communities (273 total, 2 thin omitted)

### Community 0 - "Task Data Models"
Cohesion: 0.01
Nodes (232): bool?, completed, createdAt, description, dueDate, fromEntity, id, isarId (+224 more)

### Community 1 - "Profile Data Models"
Cohesion: 0.01
Nodes (193): appVersion, avatarUrl, bio, createdAt, email, fromEntity, id, isarId (+185 more)

### Community 2 - "File Data Models"
Cohesion: 0.01
Nodes (191): createdAt, extension, fromEntity, id, isarId, mimeType, name, sizeBytes (+183 more)

### Community 3 - "Settings Data Models"
Cohesion: 0.01
Nodes (181): activeSpaceId, aiAutoSuggestions, autoSaveInterval, createdAt, defaultSpaceId, fromEntity, id, isarId (+173 more)

### Community 4 - "Calendar Data Models"
Cohesion: 0.01
Nodes (174): createdAt, description, endTime, fromEntity, id, isAllDay, isarId, location (+166 more)

### Community 5 - "Notification Data Models"
Cohesion: 0.01
Nodes (174): createdAt, fromEntity, id, isarId, isRead, message, priority, spaceId (+166 more)

### Community 6 - "Conversation Data Models"
Cohesion: 0.01
Nodes (165): content, createdAt, executedTool, fromEntity, id, isarId, messages, role (+157 more)

### Community 7 - "Activity Data Models"
Cohesion: 0.01
Nodes (164): createdAt, description, fromEntity, id, isarId, spaceId, targetType, timestamp (+156 more)

### Community 8 - "Space Data Models"
Cohesion: 0.01
Nodes (164): category, color, createdAt, description, fromEntity, icon, id, isarId (+156 more)

### Community 9 - "Note Data Models"
Cohesion: 0.01
Nodes (156): content, createdAt, fromEntity, id, isarId, isPinned, spaceId, tags (+148 more)

### Community 10 - "Isar Query Builders"
Cohesion: 0.02
Nodes (95): ActivityModelQueryFilter, ActivityModelQueryLinks, ActivityModelQueryObject, ActivityModelQueryProperty, ActivityModelQuerySortBy, ActivityModelQuerySortThenBy, ActivityModelQueryWhere, ActivityModelQueryWhereDistinct (+87 more)

### Community 11 - "Calendar UI & Timeline"
Cohesion: 0.03
Nodes (77): calendar_event_dialog.dart, ../../../core/domain/entities/calendar_event_entity.dart, ../engine/calendar_timeline_builder.dart, UnifiedTimelineItem, CalendarMode, calendarNotifierProvider, build, _buildControls (+69 more)

### Community 12 - "AI Workspace Context"
Cohesion: 0.03
Nodes (72): ../../ai/models/ai_provider.dart, ../../../ai/models/ai_request.dart, ../../../ai/network/gateway/llm_gateway.dart, ../../../ai/network/providers/ai_network_providers.dart, ../context/workspace_context_builder.dart, LLMGateway, WorkspaceContextBuilder, contextBuilder (+64 more)

### Community 13 - "Isar Service & Conversations"
Cohesion: 0.03
Nodes (70): init, _instance, isar, IsarService, deleteConversation, getConversationById, getConversations, isar (+62 more)

### Community 14 - "API Key Management"
Cohesion: 0.05
Nodes (52): ai_client_interface.dart, ../auth/api_key_manager.dart, APIKeyManager, _apiKeys, clearAllKeys, getAPIKey, hasKey, _ollamaEndpoint (+44 more)

### Community 15 - "Plugin Settings UI"
Cohesion: 0.05
Nodes (53): accent_color_picker_grid.dart, ai_provider_settings_dialog.dart, class, ConsumerWidget, ../../../core/plugins/models/plugin_manifest.dart, ../../../core/plugins/models/plugin_metadata.dart, ../../../core/plugins/providers/plugin_runtime_providers.dart, runtimePluginMetadataProvider (+45 more)

### Community 16 - "Isar Repositories"
Cohesion: 0.05
Nodes (56): ../../../core/data/local/isar/repositories/isar_activity_repository.dart, ../../../core/data/local/isar/repositories/isar_calendar_repository.dart, ../../../core/data/local/isar/repositories/isar_conversation_repository.dart, ../../../core/data/local/isar/repositories/isar_file_repository.dart, ../../../core/data/local/isar/repositories/isar_note_repository.dart, ../../../core/data/local/isar/repositories/isar_notification_repository.dart, ../../../core/data/local/isar/repositories/isar_profile_repository.dart, ../../../core/data/local/isar/repositories/isar_search_repository.dart (+48 more)

### Community 17 - "Built-in Plugins"
Cohesion: 0.05
Nodes (47): McpPlugin, AnalyticsPlugin, manifest, profileRepo, tools, CalendarPlugin, calendarRepo, manifest (+39 more)

### Community 18 - "Task Detail Screen"
Cohesion: 0.05
Nodes (49): ../../../core/domain/entities/task_entity.dart, TaskEntity, TaskGroupBy, tasksNotifierProvider, build, _controller, createState, dispose (+41 more)

### Community 19 - "File & Activity Use Cases"
Cohesion: 0.04
Nodes (52): ../../activity/providers/activity_providers.dart, ../../../core/domain/usecases/file_usecases.dart, logActivityUseCaseProvider, all, archives, copyWith, deleteFile, deleteFileUseCaseProvider (+44 more)

### Community 20 - "Knowledge Graph Exceptions"
Cohesion: 0.06
Nodes (48): KnowledgeGraphException, KnowledgeGraphNotBuiltException, KnowledgeNodeNotFoundException, message, toString, AgentAlreadyRegisteredException, AgentNotFoundException, AgentNotReadyException (+40 more)

### Community 21 - "Plugin Runtime Providers"
Cohesion: 0.05
Nodes (45): PluginRuntime, build, disablePluginUseCaseProvider, enablePluginUseCaseProvider, inspectPluginUseCaseProvider, installPluginUseCaseProvider, invokePluginToolUseCaseProvider, listPluginsUseCaseProvider (+37 more)

### Community 22 - "Settings Providers"
Cohesion: 0.04
Nodes (48): activeLanguage, aiAutoSuggestions, apiKey, autoSaveInterval, configuration, copyWith, error, isAnalyticsEnabled (+40 more)

### Community 23 - "Shared Widgets & Animations"
Cohesion: 0.04
Nodes (45): animations/animated_card.dart, animations/fade_in.dart, animations/hover_animation.dart, animations/page_transition.dart, animations/scale_in.dart, animations/slide_in.dart, dialogs/vysera_bottom_sheet.dart, dialogs/vysera_confirm_dialog.dart (+37 more)

### Community 24 - "HTTP MCP Transport"
Cohesion: 0.05
Nodes (41): close, _dio, headers, HttpMcpTransport, _notifications, open, send, url (+33 more)

### Community 25 - "App Entry & Plugin Executor"
Cohesion: 0.05
Nodes (39): app.dart, ../builtin/builtin_plugins.dart, fastHash, hash, core/data/local/isar/isar_service.dart, execute, executeOrThrow, _executionLogs (+31 more)

### Community 26 - "Notification Center UI"
Cohesion: 0.07
Nodes (36): ../../../core/domain/entities/notification_entity.dart, activeSpaceProvider, ../../core/state/providers/app_providers.dart, notificationNotifierProvider, build, _buildNotificationItemTile, _getPriorityBadgeVariant, _getTypeIcon (+28 more)

### Community 27 - "Prompt Templates & Backlinks"
Cohesion: 0.05
Nodes (36): ../../../core/services/ai/prompt_templates_engine.dart, build, onTemplateSelected, PromptTemplatePicker, BacklinkListPanel, build, currentNoteTitle, incomingLinks (+28 more)

### Community 28 - "Streaming Chat Bubble"
Cohesion: 0.05
Nodes (36): build, isStreaming, isUser, onRetry, onStop, StreamingChatBubble, text, arguments (+28 more)

### Community 29 - "MCP Hermes Tools"
Cohesion: 0.05
Nodes (37): McpHermesTool, AnalyzeWorkspaceTool, CreateCalendarEventTool, CreateNoteTool, description, execute, name, noteRepo (+29 more)

### Community 30 - "Agent Coordinator & Executor"
Cohesion: 0.08
Nodes (34): CoordinatorAgent, process, ExecutorAgent, pluginExecutor, process, HermesAgent, MemoryAgent, memoryStore (+26 more)

### Community 31 - "Settings Use Cases"
Cohesion: 0.07
Nodes (32): execute, ExportSettingsUseCase, service, execute, GetSettingsUseCase, service, execute, ImportSettingsUseCase (+24 more)

### Community 32 - "Calendar Providers"
Cohesion: 0.05
Nodes (40): CalendarNotifier, CalendarSortBy, CalendarState, calendarStateProvider, CalendarViewMode, copyWith, createEvent, deleteEvent (+32 more)

### Community 33 - "Task Use Cases & Providers"
Cohesion: 0.06
Nodes (39): ../../../core/domain/usecases/task_usecases.dart, addSubtask, copyWith, createTask, createTaskUseCaseProvider, deleteTask, deleteTaskUseCaseProvider, error (+31 more)

### Community 34 - "Agent Response Models"
Cohesion: 0.05
Nodes (35): agent_response.dart, answer, CollaborationResult, context, duration, error, id, request (+27 more)

### Community 35 - "MCP Providers & Use Cases"
Cohesion: 0.08
Nodes (36): build, callMcpToolUseCaseProvider, connectMcpServerUseCaseProvider, disconnectMcpServerUseCaseProvider, discoverMcpCapabilitiesUseCaseProvider, getMcpPromptUseCaseProvider, mcpPluginFactoryProvider, mcpServerRegistryProvider (+28 more)

### Community 36 - "AI Adapter Interface"
Cohesion: 0.08
Nodes (29): ai_adapter_interface.dart, AIProvider get, generate, provider, stream, generate, provider, stream (+21 more)

### Community 37 - "File Detail Screen"
Cohesion: 0.07
Nodes (33): FileEntity, ../engine/file_preview_engine.dart, filesNotifierProvider, build, FileDetailScreen, fileId, _formatDateTime, _metaRow (+25 more)

### Community 38 - "App Router"
Cohesion: 0.05
Nodes (36): activity, ai, AppRouter, calendar, fileDetail, files, noteDetail, notes (+28 more)

### Community 39 - "Animation Widgets"
Cohesion: 0.05
Nodes (31): hover_animation.dart, AnimatedCard, build, child, onTap, actions, build, child (+23 more)

### Community 40 - "Plugin Enable/Disable Use Cases"
Cohesion: 0.06
Nodes (33): DisablePluginUseCase, execute, registry, EnablePluginUseCase, execute, registry, _checkConflicts, _checkDependencies (+25 more)

### Community 41 - "Agent Implementations"
Cohesion: 0.08
Nodes (33): ../agents/coordinator_agent.dart, ../agents/executor_agent.dart, ../agents/memory_agent.dart, ../agents/planner_agent.dart, ../agents/researcher_agent.dart, ../agents/reviewer_agent.dart, agentMessageBusProvider, agentRegistryProvider (+25 more)

### Community 42 - "Plugin Runtime & Builtin"
Cohesion: 0.06
Nodes (33): builtin/echo_plugin.dart, builtin/echo_plugin_factory.dart, allMetadata, canLoad, disable, dispose, enable, enabled (+25 more)

### Community 43 - "Theme & Dialogs"
Cohesion: 0.06
Nodes (27): VyseraTheme, ../../../core/widgets/vysera_card.dart, build, fileContent, fileName, FilePreviewDialog, AttachmentAISummaryWidget, build (+19 more)

### Community 44 - "Agent Loop & Workflow Providers"
Cohesion: 0.08
Nodes (32): agent/agent_loop.dart, chaining/tool_chain.dart, agentLoopProvider, build, cancelWorkflowUseCaseProvider, inspectWorkflowUseCaseProvider, listWorkflowsUseCaseProvider, pauseWorkflowUseCaseProvider (+24 more)

### Community 45 - "Background Executor & Workflows"
Cohesion: 0.07
Nodes (27): background/background_executor.dart, CancelWorkflowUseCase, execute, runtime, checkpoint, InspectWorkflowUseCase, run, runs (+19 more)

### Community 46 - "Conflict Resolution & Consensus"
Cohesion: 0.07
Nodes (30): ../conflict/conflict_resolver.dart, ../consensus/consensus_engine.dart, ConflictResolver, _dataString, detectConflict, resolve, _resolved, ConsensusEngine (+22 more)

### Community 47 - "Plugin Factory Contracts"
Cohesion: 0.07
Nodes (29): ../../contracts/plugin_contract.dart, create, EchoPluginFactory, entryPoint, pluginId, executeSandboxed, IsolatePluginSandbox, create (+21 more)

### Community 48 - "Profile Repository"
Cohesion: 0.06
Nodes (29): IsarProfileRepository, getProfile, getProfileSummary, ProfileRepository, updateProfile, execute, GetProfileSummaryUseCase, GetProfileUseCase (+21 more)

### Community 49 - "AI Assistant Providers"
Cohesion: 0.06
Nodes (32): ../../../core/domain/usecases/ai_usecases.dart, ../../../core/hermes/plugins/providers/plugin_providers.dart, ../../../core/hermes/providers/hermes_core_providers.dart, activeConversation, aiNotifierProvider, AIStreamChunk, clearPromptHistory, conversations (+24 more)

### Community 50 - "Plugin Manifest Model"
Cohesion: 0.06
Nodes (31): author, copyWith, description, enabled, fromJson, id, name, permissions (+23 more)

### Community 51 - "Settings & Hermes Context"
Cohesion: 0.07
Nodes (28): SettingsEntity, activeSpace, activeTasks, conversationHistory, productivitySummary, recentActivities, recentFiles, recentNotes (+20 more)

### Community 52 - "Agent Loop Engine"
Cohesion: 0.07
Nodes (29): AgentLoop, _evaluateCondition, _executeConditionStep, _executeLlmStep, _executeParallelStep, _executeStep, _executeToolStep, _isStepFinished (+21 more)

### Community 53 - "Chat UI & Workspace Assistant"
Cohesion: 0.07
Nodes (29): ../engine/ai_workspace_assistant_engine.dart, build, ChatMessageBubble, history, isStreaming, message, onClear, onSelected (+21 more)

### Community 54 - "Knowledge Graph Builder"
Cohesion: 0.08
Nodes (29): ../analyzer/dependency_analyzer.dart, KnowledgeGraphBuilder, analyzeKnowledgeDependenciesUseCaseProvider, buildKnowledgeGraphUseCaseProvider, builtKnowledgeGraphProvider, detectKnowledgeOrphansUseCaseProvider, execute, findKnowledgePathUseCaseProvider (+21 more)

### Community 55 - "Space Repository Contract"
Cohesion: 0.08
Nodes (27): ISpaceRepository, createSpace, deleteSpace, getActiveSpace, getSpaceById, getSpaces, isar, IsarSpaceRepository (+19 more)

### Community 56 - "MCP Client"
Cohesion: 0.06
Nodes (30): callTool, clientName, clientVersion, close, connect, definition, _ensureCapability, _ensureConnected (+22 more)

### Community 57 - "Activity Repository & KG"
Cohesion: 0.07
Nodes (28): clearActivityHistory, getTimeline, isar, logActivity, _activityNode, activityRepo, build, calendarRepo (+20 more)

### Community 58 - "Vysera Button Widget"
Cohesion: 0.07
Nodes (27): build, icon, isLoading, label, onPressed, variant, VyseraButton, VyseraButtonVariant (+19 more)

### Community 59 - "Agent Descriptors & Enums"
Cohesion: 0.07
Nodes (26): agent_enums.dart, AgentDescriptor, capabilities, completedTasks, description, id, name, registeredAt (+18 more)

### Community 60 - "AI Provider Adapter Contract"
Cohesion: 0.09
Nodes (24): AIProviderType get, ../../contracts/ai_provider_adapter_contract.dart, IAIProviderAdapter, description, execute, name, parameters, AnthropicAdapter (+16 more)

### Community 61 - "Space Entity"
Cohesion: 0.07
Nodes (26): category, color, ../../../core/domain/entities/space_entity.dart, description, fromJson, icon, isFeatured, name (+18 more)

### Community 62 - "AI Provider Config"
Cohesion: 0.07
Nodes (25): ai_provider.dart, AIConfig, copyWith, defaultModel, defaultProvider, fromJson, retryCount, streamingEnabled (+17 more)

### Community 63 - "Echo Plugin"
Cohesion: 0.08
Nodes (25): EchoPlugin, _enabled, _initialized, manifest, onDisable, onEnable, onInitialize, onUnload (+17 more)

### Community 64 - "Fade Animation"
Cohesion: 0.09
Nodes (25): Animation, AnimationController, Curve, _animation, build, child, _controller, createState (+17 more)

### Community 65 - "Task Repository"
Cohesion: 0.08
Nodes (24): createTask, deleteTask, getTaskById, getTasks, TaskRepository, updateTask, activityRepo, CalculateWorkspaceHealthUseCase (+16 more)

### Community 66 - "Knowledge Graph Service"
Cohesion: 0.08
Nodes (25): _analyzer, bestPath, build, _builder, cycles, dependencies, dependencyMap, getNode (+17 more)

### Community 67 - "MCP Service"
Cohesion: 0.08
Nodes (25): buildLazyPlugin, buildPlugin, callTool, connect, connectAll, disconnect, disconnectAll, enabledServers (+17 more)

### Community 68 - "AI Provider Config & Settings"
Cohesion: 0.08
Nodes (24): ai_provider_config.dart, aiAutoSuggestions, aiEnabled, aiProviders, autoSaveInterval, base, compactMode, copyWith (+16 more)

### Community 69 - "Notification Use Cases"
Cohesion: 0.11
Nodes (24): ../../../core/domain/usecases/notification_usecases.dart, _applyFilter, copyWith, dismiss, dismissAll, dismissNotificationUseCaseProvider, error, filter (+16 more)

### Community 70 - "Task Queue"
Cohesion: 0.08
Nodes (24): _activeWorkers, cancel, _cancelled, cancelQueued, _complete, concurrency, dispose, _disposed (+16 more)

### Community 71 - "Settings Core Providers"
Cohesion: 0.11
Nodes (23): AsyncNotifier, AppSettings, aiProviderConfigProvider, AIProviderController, aiProviderControllerProvider, aiProvidersProvider, build, global (+15 more)

### Community 72 - "Agent Coordinator"
Cohesion: 0.08
Nodes (22): AgentCoordinator, dispatchTask, eventBus, lifecycleManager, notifyTaskCompleted, IPCEventBus, agentId, _agents (+14 more)

### Community 73 - "Activity Timeline Screen"
Cohesion: 0.09
Nodes (22): ../../../core/domain/entities/activity_entity.dart, activityNotifierProvider, ActivityTimelineScreen, build, _buildActivityTile, _getActivityTypeBadgeVariant, _getTargetIcon, agenda (+14 more)

### Community 74 - "Search Use Cases & Providers"
Cohesion: 0.09
Nodes (23): ../../../core/domain/entities/search_result_entity.dart, ../../../core/domain/usecases/search_usecases.dart, addRecentSearch, clearRecentSearches, copyWith, _debounceTimer, dispose, error (+15 more)

### Community 75 - "Space Use Cases & Providers"
Cohesion: 0.12
Nodes (23): ../../../core/domain/usecases/space_usecases.dart, copyWith, createSpace, createSpaceUseCaseProvider, deleteSpace, deleteSpaceUseCaseProvider, error, getActiveSpaceUseCaseProvider (+15 more)

### Community 76 - "MCP Server Registry"
Cohesion: 0.09
Nodes (20): McpServerRegistry, execute, mcpRegistry, pluginRegistry, RegisterMcpPluginUseCase, sessionManager, execute, RegisterMcpServerUseCase (+12 more)

### Community 77 - "MCP Session & Tools"
Cohesion: 0.11
Nodes (19): McpSessionManager, CallMcpToolUseCase, execute, sessionManager, ConnectMcpServerUseCase, execute, sessionManager, DisconnectMcpServerUseCase (+11 more)

### Community 78 - "Workflow Run Model"
Cohesion: 0.08
Nodes (23): addStepRun, cancellationRequested, completedSteps, createdAt, duration, error, finishedAt, fromJson (+15 more)

### Community 79 - "Workflow Runtime"
Cohesion: 0.08
Nodes (23): agentLoop, backgroundExecutor, cancelRun, checkpointFor, createRun, definition, _definitions, dispose (+15 more)

### Community 80 - "AI Service"
Cohesion: 0.11
Nodes (19): AIService, cancel, generate, AIServiceImpl, stream, totalUsage, CancelGenerationUseCase, execute (+11 more)

### Community 81 - "Calendar Repository"
Cohesion: 0.10
Nodes (20): IsarCalendarRepository, CalendarRepository, createEvent, deleteEvent, getEventById, getEvents, updateEvent, CreateCalendarEventUseCase (+12 more)

### Community 82 - "Activity Entity"
Cohesion: 0.09
Nodes (21): ActivityEntity, ActivityTargetType, ActivityType, description, fromJson, spaceId, targetType, timestamp (+13 more)

### Community 83 - "Note Detail Screen"
Cohesion: 0.13
Nodes (19): ../../../core/domain/entities/note_entity.dart, notesNotifierProvider, build, NoteDetailScreen, noteId, build, NotesListScreen, _openCreateOrEditNoteDialog (+11 more)

### Community 84 - "Hermes Memory Providers"
Cohesion: 0.09
Nodes (21): conversationSummarizerProvider, createWorkspaceSnapshotUseCaseProvider, deleteMemoryUseCaseProvider, memoryRankerProvider, memoryRetrieverProvider, retrieveMemoryUseCaseProvider, saveMemoryUseCaseProvider, summarizeConversationUseCaseProvider (+13 more)

### Community 85 - "Settings Models"
Cohesion: 0.09
Nodes (21): accent_color_settings_model.dart, accentColor, aiProvider, analyticsEnabled, apiKey, baseUrl, compactDensity, copyWith (+13 more)

### Community 86 - "AI Provider Adapters"
Cohesion: 0.10
Nodes (20): ../adapters/ai_adapter_interface.dart, adapters/anthropic_adapter.dart, adapters/gemini_adapter.dart, ../adapters/ollama_adapter.dart, adapters/ollama_local_adapter.dart, adapters/openai_adapter.dart, ../adapters/openrouter_adapter.dart, ai_service.dart (+12 more)

### Community 87 - "Multi-Agent Collaboration"
Cohesion: 0.10
Nodes (18): ../agents/hermes_agent.dart, MultiAgentService, CollaborateUseCase, execute, service, execute, RegisterAgentUseCase, service (+10 more)

### Community 88 - "Quick Capture Sheet"
Cohesion: 0.11
Nodes (21): ConsumerState, ConsumerStatefulWidget, quickCaptureNotifierProvider, build, createState, _descController, initState, _locationController (+13 more)

### Community 89 - "AI Tool Contract"
Cohesion: 0.10
Nodes (19): ../../contracts/ai_tool_contract.dart, AITool, description, execute, name, parametersSchema, IPlugin, getToolDeclarations (+11 more)

### Community 90 - "Search Repository"
Cohesion: 0.10
Nodes (19): calendarRepo, fileRepo, IsarSearchRepository, noteRepo, search, spaceRepo, taskRepo, search (+11 more)

### Community 91 - "Plugin Registry"
Cohesion: 0.09
Nodes (21): allTools, disable, dispose, enable, enabledToolNames, findTool, initialize, initializeAll (+13 more)

### Community 92 - "Language Settings Model"
Cohesion: 0.10
Nodes (20): code, copyWith, dateFormat, firstDayOfWeek, flagEmoji, fromJson, is24HourTime, label (+12 more)

### Community 93 - "MCP Session Manager"
Cohesion: 0.10
Nodes (20): ../client/mcp_client.dart, clientFor, _clients, connect, connectAll, disconnect, disconnectAll, error (+12 more)

### Community 94 - "LLM Gateway & Clients"
Cohesion: 0.10
Nodes (19): ../clients/ai_client_interface.dart, clients, config, generate, _healthMap, _recordFailure, _recordSuccess, _resolveClient (+11 more)

### Community 95 - "Activity Providers"
Cohesion: 0.12
Nodes (20): ../../../core/domain/usecases/activity_usecases.dart, activities, ActivityNotifier, ActivityState, _applyFilter, clearActivityUseCaseProvider, clearHistory, copyWith (+12 more)

### Community 96 - "Knowledge Node Model"
Cohesion: 0.10
Nodes (19): attributes, copyWith, type, entityId, fromJson, hashCode, id, label (+11 more)

### Community 97 - "Knowledge Query Engine"
Cohesion: 0.10
Nodes (20): bestPath, bfs, depth, dfs, _enumeratePaths, getNode, graph, KnowledgeQueryEngine (+12 more)

### Community 98 - "MCP Server Definition"
Cohesion: 0.10
Nodes (20): args, clientName, clientVersion, command, copyWith, description, enabled, env (+12 more)

### Community 99 - "Memory Entry Model"
Cohesion: 0.10
Nodes (19): accessCount, content, copyWith, createdAt, fromJson, id, importanceScore, lastAccessed (+11 more)

### Community 100 - "Workflow Definition"
Cohesion: 0.10
Nodes (19): copyWith, defaultMaxRetries, defaultRetryDelayMs, description, executionMode, fromJson, id, maxConcurrency (+11 more)

### Community 101 - "Settings Repository"
Cohesion: 0.10
Nodes (19): getSettings, resetSettings, saveSettings, SettingsRepository, watchSettings, exportSettings, getSettings, importSettings (+11 more)

### Community 102 - "App Theme Accents"
Cohesion: 0.10
Nodes (20): accentAmber, accentEmerald, accentRose, accentTeal, AppTheme, backgroundDark, backgroundLight, borderDark (+12 more)

### Community 103 - "Application Settings Use Cases"
Cohesion: 0.10
Nodes (19): application/usecases/export_settings_usecase.dart, application/usecases/get_settings_usecase.dart, application/usecases/import_settings_usecase.dart, application/usecases/remove_ai_provider_usecase.dart, application/usecases/reset_settings_usecase.dart, application/usecases/save_ai_provider_usecase.dart, application/usecases/set_default_ai_provider_usecase.dart, application/usecases/update_base_settings_usecase.dart (+11 more)

### Community 104 - "Quick Capture Use Cases"
Cohesion: 0.12
Nodes (19): ../../calendar/providers/calendar_providers.dart, ../../../core/domain/usecases/quick_capture_usecases.dart, copyWith, createEvent, createNote, createTask, error, isLoading (+11 more)

### Community 105 - "Multi-Agent Coordinator"
Cohesion: 0.10
Nodes (19): ../coordinator/multi_agent_coordinator.dart, agent, agentInstance, agents, collaborate, coordinator, createContext, delegate (+11 more)

### Community 106 - "AI Core Providers"
Cohesion: 0.10
Nodes (19): aiConfigProvider, aiServiceProvider, cancelGenerationUseCaseProvider, config, currentAIProviderProvider, estimateTokenUseCaseProvider, generateAIResponseUseCaseProvider, isStreaming (+11 more)

### Community 107 - "Isar Settings Repository"
Cohesion: 0.10
Nodes (18): IsarSettingsRepository, exportWorkspace, getSettings, importWorkspace, resetSettings, SettingsRepository, updateSettings, execute (+10 more)

### Community 108 - "Task Entity"
Cohesion: 0.10
Nodes (19): completed, completedSubtasksCount, description, dueDate, fromJson, id, isCompleted, labels (+11 more)

### Community 109 - "MCP Exceptions"
Cohesion: 0.13
Nodes (18): McpCapabilityNotFoundException, McpConnectionException, McpException, McpNotConnectedException, McpProtocolException, message, toString, all (+10 more)

### Community 110 - "Workflow Checkpoint"
Cohesion: 0.11
Nodes (18): createdAt, fromJson, id, resumeFromStepId, runId, snapshot, toJson, WorkflowCheckpoint (+10 more)

### Community 111 - "Workflow Builder"
Cohesion: 0.10
Nodes (19): addStep, addTag, build, _defaultMaxRetries, defaultRetries, _defaultRetryDelayMs, describe, _description (+11 more)

### Community 112 - "Rule Trigger Service"
Cohesion: 0.10
Nodes (18): actionType, activeRulesCount, addRule, getMatchingRules, id, isEnabled, name, _rules (+10 more)

### Community 113 - "Notes Providers"
Cohesion: 0.11
Nodes (19): addNote, copyWith, createNote, deleteNote, error, isLoading, loadNotes, notes (+11 more)

### Community 114 - "Theme Settings Model"
Cohesion: 0.10
Nodes (18): copyWith, enableAnimations, fromJson, highContrast, mode, pitchBlack, ThemeSettingsModel, toJson (+10 more)

### Community 115 - "File Tag Chip"
Cohesion: 0.11
Nodes (16): Color, build, color, FileTagChip, label, build, color, icon (+8 more)

### Community 116 - "Space Repository"
Cohesion: 0.11
Nodes (17): createSpace, deleteSpace, getActiveSpace, getSpaceById, getSpaces, setActiveSpace, updateSpace, CreateSpaceUseCase (+9 more)

### Community 117 - "Knowledge Graph Model"
Cohesion: 0.11
Nodes (18): addEdge, addNode, addRelationship, contains, edgeCount, fromJson, getNode, _incoming (+10 more)

### Community 118 - "Domain Notifiers"
Cohesion: 0.14
Nodes (18): McpServersNotifier, AgentsNotifier, InstalledPluginsNotifier, WorkflowRunsNotifier, WorkflowsNotifier, RuntimePluginMetadataNotifier, RuntimePluginsNotifier, activeTasks (+10 more)

### Community 119 - "Agent Message Bus"
Cohesion: 0.11
Nodes (17): AgentMessageBus, broadcast, dispose, _log, messageLog, _messages, messagesFor, publish (+9 more)

### Community 120 - "Plugin Registry Metadata"
Cohesion: 0.11
Nodes (18): allMetadata, attachInstance, contains, detachInstance, enabledManifests, instance, _instances, manifest (+10 more)

### Community 121 - "In-Memory Settings Storage"
Cohesion: 0.11
Nodes (16): delete, InMemorySettingsStorage, read, _store, write, delete, read, SettingsStorage (+8 more)

### Community 122 - "Base & Attachment Entities"
Cohesion: 0.11
Nodes (16): base_entity.dart, fileId, fromJson, spaceId, targetId, targetType, toJson, extension (+8 more)

### Community 123 - "AI Network Clients"
Cohesion: 0.11
Nodes (17): ../clients/anthropic_client.dart, ../clients/gemini_client.dart, ../clients/ollama_client.dart, ../clients/openai_client.dart, ../clients/openrouter_client.dart, aiDioProvider, apiKeyManagerProvider, clients (+9 more)

### Community 124 - "Notification Repository"
Cohesion: 0.12
Nodes (16): IsarNotificationRepository, dismissAllNotifications, dismissNotification, getPendingNotifications, markNotificationRead, NotificationRepository, scheduleNotification, dismissAll (+8 more)

### Community 125 - "File Preview Engine"
Cohesion: 0.12
Nodes (16): ../../../core/domain/entities/file_entity.dart, canPreviewInline, fileColor, fileIcon, FilePreviewEngine, FilePreviewType, formatBytes, getPreviewType (+8 more)

### Community 126 - "Profile Use Cases & Providers"
Cohesion: 0.15
Nodes (17): ../../../core/domain/entities/profile_entity.dart, ../../../core/domain/usecases/profile_usecases.dart, copyWith, error, getProfileSummaryUseCaseProvider, getProfileUseCaseProvider, isLoading, loadProfile (+9 more)

### Community 127 - "Knowledge Graph Use Cases"
Cohesion: 0.13
Nodes (15): KnowledgeGraphService, AnalyzeKnowledgeDependenciesUseCase, execute, service, cycles, DetectKnowledgeOrphansUseCase, orphans, service (+7 more)

### Community 128 - "MCP Message Model"
Cohesion: 0.11
Nodes (17): code, data, error, fromJson, id, isErrorResponse, isNotification, isRequest (+9 more)

### Community 129 - "MCP Plugin Factory"
Cohesion: 0.11
Nodes (16): buildFromDefinition, buildLazy, McpPluginFactory, sessionManager, DiscoverMcpCapabilitiesUseCase, execute, McpCapabilitySnapshot, prompts (+8 more)

### Community 130 - "Agent Task Model"
Cohesion: 0.11
Nodes (17): AgentTask, assignedAgentId, completedAt, confidence, correlationId, createdAt, error, fromJson (+9 more)

### Community 131 - "Workflow Step Definition"
Cohesion: 0.11
Nodes (17): action, branches, chainFromPrevious, children, copyWith, critical, description, fromJson (+9 more)

### Community 132 - "Plugin Lifecycle State"
Cohesion: 0.11
Nodes (16): PluginLifecycleState, callCount, disabledAt, enabled, enabledAt, extra, installedAt, lastError (+8 more)

### Community 133 - "AI Provider Config Model"
Cohesion: 0.11
Nodes (17): AIProviderConfig, apiKey, baseUrl, copyWith, enabled, fromJson, hasApiKey, hasBaseUrl (+9 more)

### Community 134 - "Theme Colors"
Cohesion: 0.11
Nodes (17): background, border, ColorsFromAudit, error, errorContainer, mutedText, onBackground, onError (+9 more)

### Community 135 - "AI Provider Settings Dialog"
Cohesion: 0.12
Nodes (17): AiProviderPreset, AiProviderSettingsModel, AiProviderSettingsDialog, _AiProviderSettingsDialogState, _apiKeyController, _baseUrlController, build, createState (+9 more)

### Community 136 - "Responsive Layouts"
Cohesion: 0.12
Nodes (15): breakpoints.dart, desktop_layout.dart, mobile_layout.dart, BentoGridLayout, build, children, body, bottomNav (+7 more)

### Community 137 - "Note Repository"
Cohesion: 0.12
Nodes (15): IsarNoteRepository, createNote, deleteNote, getNoteById, getNotes, NoteRepository, updateNote, CreateNoteUseCase (+7 more)

### Community 138 - "AI Assistant Screen"
Cohesion: 0.14
Nodes (16): ../../../core/domain/entities/conversation_entity.dart, aiAssistantNotifierProvider, AIAssistantScreen, _AIAssistantScreenState, build, createState, _inputController, _runPromptHistory (+8 more)

### Community 139 - "Productivity Use Cases"
Cohesion: 0.17
Nodes (16): ../../../core/domain/usecases/productivity_usecases.dart, calculateWorkspaceHealthUseCaseProvider, copyWith, dashboardSummary, error, getProductivityDashboardUseCaseProvider, getWeeklyAnalyticsUseCaseProvider, isLoading (+8 more)

### Community 140 - "MCP Session Model"
Cohesion: 0.12
Nodes (16): McpServerDefinition, capabilities, createdAt, definition, isConnected, lastActivityAt, McpSession, McpSessionState (+8 more)

### Community 141 - "MCP Plugin Adapter"
Cohesion: 0.12
Nodes (16): definition, description, dispose, enabled, execute, id, initialize, manifest (+8 more)

### Community 142 - "Workflow Status Models"
Cohesion: 0.12
Nodes (15): TaskStatus, WorkflowRunStatus, WorkflowStepStatus, duration, error, finishedAt, fromJson, result (+7 more)

### Community 143 - "Workflow Task Model"
Cohesion: 0.12
Nodes (16): action, args, attemptCount, createdAt, error, fromJson, id, isFinished (+8 more)

### Community 144 - "Workflow Persistence"
Cohesion: 0.12
Nodes (16): _checkpoints, _definitions, deleteCheckpoint, deleteDefinition, deleteRun, InMemoryWorkflowPersistence, loadAllDefinitions, loadAllRuns (+8 more)

### Community 145 - "App Settings Mapper"
Cohesion: 0.12
Nodes (15): AppSettingsMapper, decode, encode, _controller, dispose, getSettings, mapper, _persist (+7 more)

### Community 146 - "Vysera Bottom Sheet"
Cohesion: 0.16
Nodes (15): E, E? get, R, VyseraBottomSheet, error, errorOrNull, Failure, isFailure (+7 more)

### Community 147 - "Unified Timeline Item"
Cohesion: 0.12
Nodes (16): colorValue, copyWith, hashCode, icon, id, itemType, operator, rawEntity (+8 more)

### Community 148 - "Calendar View Scaffold"
Cohesion: 0.13
Nodes (15): CalendarViewMode, build, CalendarViewMode, CalendarViewScaffold, _CalendarViewScaffoldState, createState, _currentMode, _focusedDate (+7 more)

### Community 149 - "Isar Calendar Repository"
Cohesion: 0.13
Nodes (14): createEvent, deleteEvent, getEventById, getEvents, isar, updateEvent, calendarRepo, description (+6 more)

### Community 150 - "Conversation Repository"
Cohesion: 0.13
Nodes (14): IsarConversationRepository, ConversationRepository, deleteConversation, getConversationById, getConversations, saveConversation, AskWorkspaceAssistantUseCase, DeleteConversationUseCase (+6 more)

### Community 151 - "Knowledge Dependency Model"
Cohesion: 0.12
Nodes (15): dependencies, DependencyCycle, DependencyInfo, dependents, hasDependencies, hasDependents, hasOrphans, nodeId (+7 more)

### Community 152 - "Knowledge Relationship Model"
Cohesion: 0.12
Nodes (14): context, copyWith, type, fromJson, hashCode, id, operator, provenance (+6 more)

### Community 153 - "Execution Plan Model"
Cohesion: 0.12
Nodes (15): action, description, ExecutionStep, executionSteps, model, objective, params, provider (+7 more)

### Community 154 - "Background Executor"
Cohesion: 0.12
Nodes (15): BackgroundExecution, BackgroundExecutor, cancel, cancelled, dispose, execute, _executions, future (+7 more)

### Community 155 - "Plugin Lifecycle Manager"
Cohesion: 0.12
Nodes (15): copyWith, description, getAllPlugins, getPlugin, id, lastError, name, PluginLifecycleManager (+7 more)

### Community 156 - "Backlink Indexer"
Cohesion: 0.12
Nodes (14): BacklinkIndexerService, getNode, _graph, GraphNode, incomingLinks, indexNote, nodeCount, outgoingLinks (+6 more)

### Community 157 - "Settings Service Impl"
Cohesion: 0.12
Nodes (15): _cache, exportSettings, getSettings, importSettings, mapper, removeAIProvider, repository, resetSettings (+7 more)

### Community 158 - "Note Editor View"
Cohesion: 0.13
Nodes (15): build, _contentController, createState, dispose, initialContent, initialTitle, initState, _insertMarkdown (+7 more)

### Community 159 - "App Shell & Navigation"
Cohesion: 0.12
Nodes (15): ../../features/notifications/providers/notification_providers.dart, ../../features/quick_capture/widgets/quick_capture_sheet.dart, ../../features/search/dialogs/global_search_dialog.dart, package:flutter/services.dart, _calculateSelectedIndex, child, currentLocation, icon (+7 more)

### Community 160 - "Search Field Widget"
Cohesion: 0.12
Nodes (14): build, controller, onChanged, placeholder, VyseraSearchField, build, controller, label (+6 more)

### Community 161 - "IPC Event Bus"
Cohesion: 0.13
Nodes (14): _controller, dispose, eventType, id, IPCEvent, listenForTarget, listenForType, payload (+6 more)

### Community 162 - "File Repository"
Cohesion: 0.14
Nodes (13): IsarFileRepository, deleteFile, FileRepository, getFileById, getFiles, saveFile, DeleteFileUseCase, execute (+5 more)

### Community 163 - "Knowledge Graph & Relationships"
Cohesion: 0.14
Nodes (13): KnowledgeGraph, _addBidirectional, graph, inferAll, inferFor, RelationshipResolver, _sharesSignificantToken, _significantTokens (+5 more)

### Community 164 - "Knowledge Path Model"
Cohesion: 0.13
Nodes (14): edges, isEmpty, isNotEmpty, KnowledgePath, length, node, nodes, render (+6 more)

### Community 165 - "MCP Prompt Model"
Cohesion: 0.13
Nodes (13): arguments, description, fromJson, McpPrompt, McpPromptArgument, name, required, toJson (+5 more)

### Community 166 - "Settings Validator"
Cohesion: 0.13
Nodes (14): isValid, _isValidUrl, knownProviders, maxAutoSaveInterval, minAutoSaveInterval, SettingsValidator, supportedLanguages, supportedThemes (+6 more)

### Community 167 - "AI Workspace Assistant Engine"
Cohesion: 0.13
Nodes (14): AIQuickAction, AIWorkspaceAssistantEngine, all, analyzeProgress, buildContextAwarePrompt, buildConversationHistorySummary, createTask, label (+6 more)

### Community 168 - "AI Request Model"
Cohesion: 0.14
Nodes (13): AIRequest, attachments, conversationId, copyWith, fromJson, maxTokens, metadata, prompt (+5 more)

### Community 169 - "Activity Repository"
Cohesion: 0.15
Nodes (12): IsarActivityRepository, ActivityRepository, clearActivityHistory, getTimeline, logActivity, ClearActivityUseCase, execute, GetTimelineUseCase (+4 more)

### Community 170 - "Conversation Entity"
Cohesion: 0.14
Nodes (13): ChatMessageEntity, content, copyWith, executedTool, fromJson, id, MessageRole, messages (+5 more)

### Community 171 - "Notification Entity"
Cohesion: 0.14
Nodes (13): copyWith, fromJson, isRead, message, NotificationPriority, NotificationStatus, NotificationType, priority (+5 more)

### Community 172 - "Agent Registry"
Cohesion: 0.14
Nodes (13): _agents, contains, descriptors, disposeAll, _events, find, findByRole, findFirstByRole (+5 more)

### Community 173 - "AI Assistant View"
Cohesion: 0.15
Nodes (13): ../../../core/services/ai/ai_service_factory.dart, AIAssistantView, _AIAssistantViewState, _aiFactory, build, createState, dispose, _inputController (+5 more)

### Community 174 - "App Shell & Automation"
Cohesion: 0.18
Nodes (13): ../../../core/services/automation/rule_trigger_service.dart, AppShellScaffold, _AppShellScaffoldState, build, createState, _rules, WorkflowBuilderScreen, _WorkflowBuilderScreenState (+5 more)

### Community 175 - "Local Backup Restore"
Cohesion: 0.14
Nodes (13): _archivePayloads, backupCount, _backups, _collectWorkspaceData, createBackup, deleteBackup, _encryptionManager, _generateChecksum (+5 more)

### Community 176 - "Semantic Search Engine"
Cohesion: 0.14
Nodes (13): content, document, id, _index, indexDocument, indexedCount, score, search (+5 more)

### Community 177 - "Global Search Dialog"
Cohesion: 0.15
Nodes (13): ../../../core/services/search/global_search_indexer.dart, build, createState, dispose, GlobalSearchDialog, _GlobalSearchDialogState, initialResults, onCategoryChanged (+5 more)

### Community 178 - "Vysera Card"
Cohesion: 0.14
Nodes (12): build, child, onTap, padding, VyseraCard, EdgeInsetsGeometry?, build, child (+4 more)

### Community 179 - "BYO Key Input"
Cohesion: 0.15
Nodes (13): build, BYOKeyInputTile, _BYOKeyInputTileState, createState, dispose, _getProviderIcon, _getProviderTitle, initialKey (+5 more)

### Community 180 - "AI Adapter Implementations"
Cohesion: 0.26
Nodes (13): AIResponse, AIAdapter, AnthropicAdapter, GeminiAdapter, OllamaAdapter, OpenAIAdapter, OpenRouterAdapter, AIClient (+5 more)

### Community 181 - "AI Provider Adapter Models"
Cohesion: 0.15
Nodes (12): AIMessage, AIProviderType, AIResponse, content, fromJson, generateResponse, modelName, providerName (+4 more)

### Community 182 - "MCP Resource Model"
Cohesion: 0.15
Nodes (12): contents, description, fromJson, isError, McpResource, McpResourceContent, McpResourceResult, mimeType (+4 more)

### Community 183 - "Local Database Service"
Cohesion: 0.15
Nodes (12): encryptionManager, getDecrypted, initialize, _isInitialized, keyStorage, LocalDatabaseService, _localStore, putEncrypted (+4 more)

### Community 184 - "Backup Manifest Model"
Cohesion: 0.15
Nodes (12): appVersion, backupId, BackupScope, checksumHex, createdAt, fromJson, isEncrypted, label (+4 more)

### Community 185 - "Slide-in Animation"
Cohesion: 0.17
Nodes (12): Offset, _animation, beginOffset, build, child, _controller, createState, dispose (+4 more)

### Community 186 - "Provider Health Model"
Cohesion: 0.17
Nodes (11): copyWith, isAvailable, lastError, latency, provider, ProviderHealth, successfulRequests, successRate (+3 more)

### Community 187 - "Persistent Repositories"
Cohesion: 0.17
Nodes (11): ../local/isar/repositories/isar_activity_repository.dart, ../local/isar/repositories/isar_calendar_repository.dart, ../local/isar/repositories/isar_conversation_repository.dart, ../local/isar/repositories/isar_file_repository.dart, ../local/isar/repositories/isar_note_repository.dart, ../local/isar/repositories/isar_notification_repository.dart, ../local/isar/repositories/isar_profile_repository.dart, ../local/isar/repositories/isar_search_repository.dart (+3 more)

### Community 188 - "Memory Retriever"
Cohesion: 0.18
Nodes (10): MemoryRetriever, ranker, retrieveRelevantMemories, store, execute, RetrieveMemoryUseCase, retriever, ../models/memory_type.dart (+2 more)

### Community 189 - "Memory Store"
Cohesion: 0.18
Nodes (11): clear, delete, getById, HermesMemoryStore, important, MemoryStore, recent, save (+3 more)

### Community 190 - "Conversation Summarizer"
Cohesion: 0.18
Nodes (10): ConversationSummarizer, memoryStore, shouldSummarize, summarizeAndPersist, threshold, execute, SummarizeConversationUseCase, summarizer (+2 more)

### Community 191 - "Hermes Response Model"
Cohesion: 0.17
Nodes (11): ExecutionPlan, executedToolLogs, executionPlan, HermesResponse, latency, model, provider, text (+3 more)

### Community 192 - "Agent Message Model"
Cohesion: 0.17
Nodes (11): AgentMessage, correlationId, fromAgentId, fromJson, id, payload, timestamp, toAgentId (+3 more)

### Community 193 - "Plugin Execution Result"
Cohesion: 0.17
Nodes (11): data, duration, error, errorType, PluginExecutionErrorType, PluginExecutionResult, pluginId, success (+3 more)

### Community 194 - "Retry Policy"
Cohesion: 0.17
Nodes (11): delayForAttempt, exponentialBackoff, fromJson, isRetryable, maxRetries, none, nonRetryableErrors, retryDelayMs (+3 more)

### Community 195 - "Prompt Templates Engine"
Cohesion: 0.17
Nodes (11): _builtInTemplates, category, formatUserPrompt, getTemplateById, getTemplates, id, name, PromptTemplate (+3 more)

### Community 196 - "Settings Update Use Cases"
Cohesion: 0.17
Nodes (10): execute, service, UpdateBaseSettingsUseCase, create, exportSchemaVersion, SettingsDefaults, settingsKey, _ (+2 more)

### Community 197 - "Settings Tile Widget"
Cohesion: 0.17
Nodes (11): build, enabled, icon, onChanged, onTap, SettingsSwitchTile, SettingsTile, subtitle (+3 more)

### Community 198 - "Isar Collection Models"
Cohesion: 0.18
Nodes (11): @collection, ActivityModel, CalendarModel, ConversationModel, FileModel, NoteModel, NotificationModel, ProfileModel (+3 more)

### Community 199 - "AI Exceptions"
Cohesion: 0.24
Nodes (10): AICancelledException, AIException, AIProviderException, AITimeoutException, code, details, message, provider (+2 more)

### Community 200 - "Profile Entity"
Cohesion: 0.18
Nodes (10): appVersion, avatarUrl, bio, copyWith, email, fromJson, joinedDate, name (+2 more)

### Community 201 - "Search Result Entity"
Cohesion: 0.18
Nodes (10): id, routeUrl, score, SearchResultEntity, SearchResultType, snippet, spaceId, spaceName (+2 more)

### Community 202 - "Settings Entity"
Cohesion: 0.18
Nodes (10): aiAutoSuggestions, autoSaveInterval, copyWith, defaultSpaceId, fromJson, language, notificationsEnabled, soundEnabled (+2 more)

### Community 203 - "Workspace Snapshot Service"
Cohesion: 0.18
Nodes (10): activityRepo, calendarRepo, createSnapshot, fileRepo, memoryStore, noteRepo, profileRepo, settingsRepo (+2 more)

### Community 204 - "Plugin Execution Log"
Cohesion: 0.18
Nodes (10): duration, error, outputSummary, PluginExecutionLog, pluginId, success, timestamp, toJson (+2 more)

### Community 205 - "AI Assistant State & Providers"
Cohesion: 0.22
Nodes (11): pluginExecutorProvider, workspaceContextBuilderProvider, AiAssistantNotifier, AiAssistantState, askWorkspaceAssistantUseCaseProvider, createNewConversation, getConversationsUseCaseProvider, loadConversations (+3 more)

### Community 206 - "Workflow State Machine"
Cohesion: 0.18
Nodes (10): canTransition, _isFinishedStep, _legalTransitions, transition, transitionStep, WorkflowStateMachine, models/workflow_exception.dart, models/workflow_status.dart (+2 more)

### Community 207 - "Isar Model Indexes"
Cohesion: 0.18
Nodes (11): ActivityModelByIndex, CalendarModelByIndex, ConversationModelByIndex, FileModelByIndex, NoteModelByIndex, NotificationModelByIndex, ProfileModelByIndex, SettingsModelByIndex (+3 more)

### Community 208 - "File Explorer List Tile"
Cohesion: 0.18
Nodes (10): build, file, FileExplorerListTile, _formatBytes, _getFileColor, _getFileIcon, onDelete, onRename (+2 more)

### Community 209 - "Accent Color Model"
Cohesion: 0.18
Nodes (10): copyWith, customPrimaryColorValue, fromJson, label, primaryColor, secondaryColor, selectedPreset, toJson (+2 more)

### Community 210 - "MCP Capabilities"
Cohesion: 0.20
Nodes (9): bool get, fromJson, isEmpty, logging, McpServerCapabilities, prompts, resources, toJson (+1 more)

### Community 211 - "Calendar Event Entity"
Cohesion: 0.20
Nodes (9): description, endTime, fromJson, isAllDay, location, spaceId, startTime, title (+1 more)

### Community 212 - "Note Entity"
Cohesion: 0.20
Nodes (9): content, copyWith, fromJson, isPinned, NoteEntity, spaceId, tags, title (+1 more)

### Community 213 - "Performance Profiler"
Cohesion: 0.20
Nodes (9): getAverageMetricMs, metricName, _metrics, PerformanceMetric, PerformanceProfilerService, recordMetric, timestamp, totalRecordedMetrics (+1 more)

### Community 214 - "Vysera Sidebar"
Cohesion: 0.20
Nodes (9): activeRoute, build, icon, items, label, onRouteSelected, route, VyseraSidebar (+1 more)

### Community 215 - "Hermes Agent Base"
Cohesion: 0.22
Nodes (8): AgentRole get, descriptor, dispose, handleMessage, id, initialize, process, role

### Community 216 - "Token Usage Model"
Cohesion: 0.22
Nodes (8): calculate, completionTokens, estimatedCost, fromJson, promptTokens, toJson, TokenUsage, totalTokens

### Community 217 - "Settings Screen"
Cohesion: 0.22
Nodes (8): ../../../core/contracts/ai_provider_adapter_contract.dart, build, createState, SettingsScreen, _SettingsScreenState, SettingsScreen, ../widgets/byo_key_input_tile.dart, ../widgets/plugin_management_tile.dart

### Community 218 - "Dependency Analyzer"
Cohesion: 0.22
Nodes (8): analyze, DependencyAnalyzer, dependencyMap, detectCycles, detectOrphans, graph, transitiveDependencies, KnowledgeNode

### Community 219 - "Memory Ranker"
Cohesion: 0.22
Nodes (7): calculateScore, MemoryRanker, rankMemories, execute, store, UpdateMemoryUseCase, ../models/memory_entry.dart

### Community 220 - "Memory Use Cases"
Cohesion: 0.22
Nodes (7): DeleteMemoryUseCase, execute, store, execute, SaveMemoryUseCase, store, ../stores/memory_store.dart

### Community 221 - "Parallel Executor"
Cohesion: 0.22
Nodes (8): concurrency, errors, hasErrors, ParallelExecutor, ParallelResult, results, toJson, dart:collection

### Community 222 - "Workflow Use Cases"
Cohesion: 0.22
Nodes (7): execute, ListWorkflowsUseCase, runtime, execute, RegisterWorkflowUseCase, runtime, models/workflow_definition.dart

### Community 223 - "Plugin Capability Model"
Cohesion: 0.22
Nodes (8): description, fromJson, hashCode, id, operator, PluginCapability, toJson, int get

### Community 224 - "Border Radius Tokens"
Cohesion: 0.22
Nodes (8): BorderRadiusValues, full, lg, md, none, sm, xl, xxl

### Community 225 - "Backup Restore Card"
Cohesion: 0.22
Nodes (8): BackupRestoreManifestModel, BackupRestoreCard, build, isProcessing, lastBackupManifest, onCreateBackup, onRestoreBackup, ../models/backup_restore_manifest_model.dart

### Community 226 - "Vysera Top App Bar"
Cohesion: 0.22
Nodes (8): PreferredSizeWidget, actions, build, leading, preferredSize, title, VyseraTopAppBar, Size get

### Community 227 - "Confirm Dialog Widget"
Cohesion: 0.22
Nodes (8): build, cancelLabel, confirmLabel, message, onConfirm, show, title, VyseraConfirmDialog

### Community 228 - "Plugin Contract"
Cohesion: 0.25
Nodes (7): description, execute, id, name, onDisable, onEnable, version

### Community 229 - "Plugin Context"
Cohesion: 0.25
Nodes (7): logInfo, manifest, metadata, PluginContext, pluginId, runtime, toJson

### Community 230 - "Document Parser Engine"
Cohesion: 0.25
Nodes (7): characterCount, DocumentParserEngine, extension, fileName, ParsedDocument, parseTextContent, rawText

### Community 231 - "Settings Validation Result"
Cohesion: 0.25
Nodes (7): errorFor, errors, invalid, isValid, SettingsValidationResult, toString, valid

### Community 232 - "Spacing Tokens"
Cohesion: 0.25
Nodes (7): containerMaxWidth, lg, md, sm, SpacingValues, unit, xl

### Community 233 - "Typography Tokens"
Cohesion: 0.25
Nodes (7): bodyLarge, displayLarge, displayMedium, headlineLarge, labelSmall, TypographySpecs, static const TextStyle

### Community 234 - "Note List Screen"
Cohesion: 0.29
Nodes (7): build, createState, dispose, NoteListScreen, _NoteListScreenState, _searchController, _searchQuery

### Community 235 - "Focus Mode Dialog"
Cohesion: 0.29
Nodes (7): build, createState, FocusModeDialog, _FocusModeDialogState, _formatTime, _isRunning, _seconds

### Community 236 - "Today Summary Providers"
Cohesion: 0.25
Nodes (7): completedTasksCount, getSummary, greeting, pendingTasksCount, TodaySummary, TodaySummaryNotifier, totalNotesCount

### Community 237 - "Hover Animation"
Cohesion: 0.29
Nodes (7): build, child, createState, HoverAnimation, _HoverAnimationState, _isHovered, scale

### Community 238 - "Responsive Breakpoints"
Cohesion: 0.25
Nodes (7): Breakpoints, isDesktop, isMobile, isTablet, mobileMax, tabletMax, static const double

### Community 239 - "Builtin Plugin Definitions"
Cohesion: 0.29
Nodes (6): analytics_plugin.dart, calendar_plugin.dart, notes_plugin.dart, search_plugin.dart, task_plugin.dart, workspace_plugin.dart

### Community 240 - "MCP Tool Model"
Cohesion: 0.29
Nodes (6): description, fromJson, inputSchema, McpTool, name, toJson

### Community 241 - "Conversation Manager"
Cohesion: 0.29
Nodes (6): appendMessages, clearConversation, ConversationManager, conversationRepo, getOrCreateConversation, ../../domain/repositories/conversation_repository.dart

### Community 242 - "Hermes Context Panel"
Cohesion: 0.29
Nodes (6): ../../../core/hermes/models/hermes_context.dart, HermesContext, build, context, _statRow, WorkspaceContextPanel

### Community 243 - "Plugin Management Tile"
Cohesion: 0.29
Nodes (6): ../../../core/plugins/plugin_lifecycle_manager.dart, build, onToggleEnabled, plugin, PluginManagementTile, PluginMetadata

### Community 244 - "Storage Service"
Cohesion: 0.29
Nodes (6): clear, getString, init, remove, setString, StorageService

### Community 245 - "Focus Mode Providers"
Cohesion: 0.29
Nodes (6): copyWith, FocusModeState, FocusSessionMode, isRunning, mode, remainingSeconds

### Community 246 - "Habit Tracker Providers"
Cohesion: 0.29
Nodes (6): copyWith, HabitItem, id, isCompletedToday, streakDays, title

### Community 247 - "Habit Tracker Screen"
Cohesion: 0.33
Nodes (6): build, createState, _habits, HabitTrackerScreen, _HabitTrackerScreenState, ../providers/habit_tracker_providers.dart

### Community 248 - "Mobile Layout"
Cohesion: 0.29
Nodes (6): body, bottomNav, build, floatingActionButton, MobileLayout, topAppBar

### Community 249 - "Vysera Dropdown"
Cohesion: 0.29
Nodes (6): build, items, label, onChanged, value, VyseraDropdown

### Community 250 - "Search Use Cases"
Cohesion: 0.33
Nodes (5): execute, repository, SearchUseCase, ../repositories/search_repository.dart, ../../../shared/result.dart

### Community 251 - "Knowledge Path Use Cases"
Cohesion: 0.33
Nodes (5): execute, FindKnowledgePathUseCase, service, ../models/knowledge_path.dart, ../models/knowledge_relationship_type.dart

### Community 252 - "Tool Execution Use Cases"
Cohesion: 0.33
Nodes (5): execute, ExecuteToolUseCase, executor, ../plugins/models/plugin_execution_result.dart, ../plugins/plugin_executor.dart

### Community 253 - "Plugin Tool Model"
Cohesion: 0.33
Nodes (5): description, mutates, name, parameters, PluginTool

### Community 254 - "Automation Rule Tile"
Cohesion: 0.33
Nodes (5): AutomationRule, build, onToggle, rule, RuleTileCard

### Community 255 - "Skeleton Loader"
Cohesion: 0.33
Nodes (5): borderRadius, build, height, VyseraSkeletonLoader, width

### Community 256 - "App Shell Scaffold"
Cohesion: 0.33
Nodes (5): build, child, createState, onDestinationSelected, selectedIndex

### Community 257 - "Skeleton Loader Variants"
Cohesion: 0.33
Nodes (5): borderRadius, build, height, VyseraSkeletonLoader, width

### Community 258 - "Desktop Layout"
Cohesion: 0.33
Nodes (5): body, build, DesktopLayout, sidebar, topAppBar

### Community 259 - "Vysera Avatar"
Cohesion: 0.33
Nodes (5): build, imageUrl, name, radius, VyseraAvatar

### Community 260 - "Vysera Badge"
Cohesion: 0.33
Nodes (5): build, label, variant, VyseraBadge, VyseraBadgeVariant

### Community 261 - "Vysera Checkbox"
Cohesion: 0.33
Nodes (5): build, label, onChanged, value, VyseraCheckbox

### Community 262 - "Vysera Chip"
Cohesion: 0.33
Nodes (5): build, isSelected, label, onTap, VyseraChip

### Community 263 - "App Root Widget"
Cohesion: 0.40
Nodes (4): build, VyseraApp, core/router/app_router.dart, core/theme/app_theme.dart

### Community 264 - "Knowledge Graph Build Use Cases"
Cohesion: 0.40
Nodes (4): BuildKnowledgeGraphUseCase, execute, service, ../models/knowledge_graph.dart

### Community 265 - "File Attachment AI Service"
Cohesion: 0.40
Nodes (4): chunkContent, FileAttachmentAIService, generateSummarizationPrompt, document_parser_engine.dart

### Community 266 - "Theme Token Exports"
Cohesion: 0.40
Nodes (4): package:vysera/core/theme/tokens/border_radius.dart, package:vysera/core/theme/tokens/colors.dart, package:vysera/core/theme/tokens/spacing.dart, package:vysera/core/theme/tokens/typography.dart

### Community 267 - "Hermes Provider Wiring"
Cohesion: 0.50
Nodes (4): knowledgeGraphServiceProvider, memoryStoreProvider, registerBuiltinAgents, hermesPlannerProvider

### Community 268 - "Plugin Permissions"
Cohesion: 0.50
Nodes (3): fromName, label, PluginPermission

### Community 269 - "Plugin Permissions Variant"
Cohesion: 0.50
Nodes (3): fromName, label, PluginPermission

### Community 270 - "Embedded Chat Models"
Cohesion: 0.67
Nodes (3): @embedded, ChatMessageModel, SubtaskItemModel

## Knowledge Gaps
- **5090 isolated node(s):** `build`, `AgentCoordinator`, `eventBus`, `lifecycleManager`, `dispatchTask` (+5085 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `SearchRepository` connect `Search Repository` to `Isar Repositories`, `Built-in Plugins`, `Search Use Cases`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Why does `NoteRepository` connect `Note Repository` to `Task Repository`, `Workspace Snapshot Service`, `Profile Repository`, `Calendar Repository`, `Built-in Plugins`, `Isar Repositories`, `Space Repository Contract`, `Activity Repository & KG`, `Search Repository`, `MCP Hermes Tools`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **What connects `build`, `AgentCoordinator`, `eventBus` to the rest of the system?**
  _5090 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Task Data Models` be split into smaller, more focused modules?**
  _Cohesion score 0.008583690987124463 - nodes in this community are weakly interconnected._
- **Should `Profile Data Models` be split into smaller, more focused modules?**
  _Cohesion score 0.010309278350515464 - nodes in this community are weakly interconnected._
- **Should `File Data Models` be split into smaller, more focused modules?**
  _Cohesion score 0.010416666666666666 - nodes in this community are weakly interconnected._
- **Should `Settings Data Models` be split into smaller, more focused modules?**
  _Cohesion score 0.01098901098901099 - nodes in this community are weakly interconnected._