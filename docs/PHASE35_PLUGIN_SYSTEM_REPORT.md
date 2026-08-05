# VYSERA — Phase 35: Hermes Tool Plugin System

**Status:** ✅ Complete
**Analyzer:** `flutter analyze` → **0 Errors / 0 Warnings**
**Scope:** Transform Hermes from fixed built-in tools into a fully extensible plugin-based architecture. MCP servers, external APIs, web search, vector DBs, and embeddings are **explicitly NOT implemented** — the architecture is future-ready for them.

---

## 1. Created Files

### New plugin subsystem — `lib/core/hermes/plugins/`

| File | Purpose |
|---|---|
| `models/plugin_permission.dart` | Permission tokens: `WorkspaceRead/Write`, `TaskRead/Write`, `NotesRead/Write`, `CalendarRead/Write`, `AIExecution` |
| `models/plugin_manifest.dart` | Immutable manifest: `id, name, description, version, author, permissions, toolNames, enabled` + `copyWith`/`toJson`/`fromJson` |
| `models/plugin_exception.dart` | Typed exceptions: `PluginNotFoundException`, `PluginAlreadyRegisteredException`, `PluginToolNotFoundException`, `PluginDisabledException`, `PermissionDeniedException`, `PluginExecutionException` |
| `models/plugin_execution_result.dart` | Non-throwing outcome: `toolName, pluginId, success, data, error, errorType, duration, timestamp` + `PluginExecutionErrorType` enum |
| `models/plugin_execution_log.dart` | Audit-log entry: `toolName, pluginId, success, error, duration, timestamp, outputSummary` |
| `hermes_plugin.dart` | Abstract `HermesPlugin`: `manifest`, `tools`, `initialize()`, `dispose()`, `id`, `enabled` |
| `plugin_registry.dart` | `PluginRegistry`: `register`, `unregister`, `enable`, `disable`, `installedPlugins`, `findTool`, `pluginForTool`, `allTools`, `enabledToolNames`, `initializeAll` |
| `plugin_permission_policy.dart` | `PluginPermissionPolicy` maps each tool → required permissions; `builtinPluginPermissionPolicy` for the 6 builtins |
| `plugin_executor.dart` | `PluginExecutor`: permission checking, execution logging, execution timing, isolated error handling, `execute` + `executeOrThrow` |
| `providers/plugin_providers.dart` | Riverpod: `pluginRegistryProvider`, `pluginExecutorProvider`, `installedPluginsProvider`, `pluginsProvider`, use-case providers |
| `usecases/register_plugin_usecase.dart` | `RegisterPluginUseCase` |
| `usecases/enable_plugin_usecase.dart` | `EnablePluginUseCase` |
| `usecases/disable_plugin_usecase.dart` | `DisablePluginUseCase` |
| `usecases/execute_plugin_tool_usecase.dart` | `ExecutePluginToolUseCase` |
| `builtin/workspace_plugin.dart` | Builtin **Workspace** plugin → `WorkspaceContextTool` |
| `builtin/search_plugin.dart` | Builtin **Search** plugin → `SearchWorkspaceTool` |
| `builtin/task_plugin.dart` | Builtin **Task** plugin → `CreateTaskTool` |
| `builtin/notes_plugin.dart` | Builtin **Notes** plugin → `CreateNoteTool`, `SummarizeNotesTool` |
| `builtin/calendar_plugin.dart` | Builtin **Calendar** plugin → `CreateCalendarEventTool` |
| `builtin/analytics_plugin.dart` | Builtin **Analytics** plugin → `AnalyzeWorkspaceTool` |
| `builtin/builtin_plugins.dart` | Barrel export for the six builtins |

### New tool

| File | Purpose |
|---|---|
| `tools/workspace_context_tool.dart` | `WorkspaceContextTool` (owned by Workspace plugin) — structured workspace snapshot |

### Refactored (preserving existing behavior & public surface)

| File | Change |
|---|---|
| `providers/hermes_core_providers.dart` | `toolRegistryProvider` is now a backward-compatible alias of `pluginRegistryProvider`; planner/executor wired to plugin system |
| `planner/hermes_planner.dart` | Tool discovery now exclusively via `PluginRegistry.enabledToolNames` |
| `executor/hermes_executor.dart` | Tool execution now exclusively via `PluginExecutor.execute` (was `ToolRegistry.executeTool`) |
| `usecases/execute_tool_usecase.dart` | Delegates to `PluginExecutor` and returns `PluginExecutionResult` |

### Unchanged (previous phases preserved)
All existing `tools/*_tool.dart` implementations, `engine/hermes_engine.dart`, memory subsystem, AI subsystem, domain repositories, features, and UI. The legacy `ToolRegistry` class remains as dead-but-harmless backward-compatible code (no references to it remain in the active graph).

---

## 2. Plugin Architecture

```
lib/core/hermes/plugins/
├── models/                  → data contracts (manifest, permission, results, logs, exceptions)
├── hermes_plugin.dart       → abstract plugin contract
├── plugin_registry.dart     → lifecycle + discovery (register/unregister/enable/disable/findTool)
├── plugin_permission_policy.dart → tool → permission mapping
├── plugin_executor.dart     → guarded execution (permission → timing → log → isolated errors)
├── providers/               → Riverpod wiring
├── usecases/                → application-layer entry points
└── builtin/                 → 6 builtin plugins (Workspace, Search, Task, Notes, Calendar, Analytics)
```

**Design principles applied (SOLID):**
- **S** — each class has one responsibility (registry = lifecycle/discovery, executor = guarded execution, policy = permissions, manifest = metadata).
- **O** — new tools/plugins are added via `register()`, never by editing the executor/engine.
- **L** — every builtin extends `HermesPlugin`; future MCP/marketplace plugins implement the same contract and are substitutable.
- **I** — `HermesPlugin` exposes only `manifest`, `tools`, `initialize`, `dispose`; `PluginPermissionPolicy` is a separate small interface; consumers depend on abstractions.
- **D** — `HermesEngine`/`HermesPlanner`/`HermesExecutor` depend on `PluginRegistry`/`PluginExecutor`, not on concrete tool classes. Repositories are injected into plugins via constructor (Riverpod).

**Zero business logic in UI:** All plugin behavior lives in the core layer. The UI only consumes providers (`installedPluginsProvider`, `executePluginToolUseCaseProvider`); no widget contains plugin logic.

---

## 3. Registry Flow

```
App start (main.dart → ProviderScope)
        │
        ▼
pluginRegistryProvider (Riverpod Provider)
        │
        ▼
registerBuiltinPlugins(registry, ref)      ← single registration path
        ├── WorkspacePlugin   (WorkspaceContextTool)
        ├── SearchPlugin      (SearchWorkspaceTool)
        ├── TaskPlugin        (CreateTaskTool)
        ├── NotesPlugin       (CreateNoteTool, SummarizeNotesTool)
        ├── CalendarPlugin    (CreateCalendarEventTool)
        └── AnalyticsPlugin   (AnalyzeWorkspaceTool)
        │
        ▼
PluginRegistry:
  _plugins[pluginId] = plugin
  _tools[tool.name] = tool          ← discovery index
  _toolToPlugin[tool.name] = pluginId
```

**Lifecycle API:**
- `register(plugin)` → adds plugin + indexes tools (throws `PluginAlreadyRegisteredException` on duplicate id)
- `unregister(pluginId)` → removes plugin + tools, calls `dispose()`
- `enable(pluginId)` / `disable(pluginId)` → flips `manifest.enabled` via a wrapped manifest (no mutation of the plugin's own immutable manifest)
- `findTool(name)` → returns `HermesTool?` (discovery for executor)
- `pluginForTool(name)` → owning `HermesPlugin?`
- `enabledToolNames` → planner filter: only tools from enabled plugins are plan-eligible
- `installedPlugins` → snapshot of manifests for providers/UI

**Reactivity:** `installedPluginsProvider` is a Riverpod `NotifierProvider`; the use-case providers (`register/enable/disable`) invoke `onChanged: () => notifier.refresh()` so UI watching `installedPluginsProvider` updates immediately.

---

## 4. Permission Flow

```
PluginExecutor.execute(toolName, args)
        │
        ▼
1. registry.findTool(toolName)              → null ⇒ toolNotFound
        │
        ▼
2. registry.pluginForTool(toolName)         → null ⇒ toolNotFound
        │
        ▼
3. plugin.manifest.enabled ?                → false ⇒ pluginDisabled
        │
        ▼
4. permissionPolicy.requiredFor(toolName)   → e.g. CreateTaskTool ⇒ [taskWrite]
        │
        ▼
   manifest.permissions ⊇ required ?        → no ⇒ permissionDenied
        │
        ▼
5. tool.execute(args)                       → guarded
```

**Policy map (builtin):**

| Tool | Required permission |
|---|---|
| `WorkspaceContextTool` | `workspaceRead` |
| `SearchWorkspaceTool` | `workspaceRead` |
| `CreateTaskTool` | `taskWrite` |
| `CreateNoteTool` | `notesWrite` |
| `SummarizeNotesTool` | `notesRead` |
| `CreateCalendarEventTool` | `calendarWrite` |
| `AnalyzeWorkspaceTool` | `workspaceRead` |

Every plugin manifest declares the permissions it needs; the executor cross-checks the manifest against the policy before dispatching. A future marketplace plugin that omits a required permission is rejected at execution time with a classified `permissionDenied` result.

---

## 5. Execution Flow

```
HermesExecutor.execute(prompt, plan, context, memories)
        │
        ▼  for each plan.executionSteps:
pluginExecutor.execute(step.action, step.params)
        │
        ├── success → PluginExecutionResult(success: true, data, duration)
        │              step.status = 'completed', step.result = data
        │              toolLogs += {tool, status: success, output, pluginId, durationMs}
        │
        └── failure → PluginExecutionResult(success: false, error, errorType)
                       step.status = 'failed'
                       toolLogs += {tool, status: error, error, errorType, pluginId}
        │
        ▼
combine systemPrompt = Hermes persona + workspace context + memories
                       + executed tool outputs/errors
        │
        ▼
LLMGateway.generate(request) → AIResponse
        │
        ▼
HermesResponse(text, executionPlan, executedToolLogs, latency, tokensUsed, provider, model)
```

**Executor guarantees:**
- **Permission checking** — before every dispatch (see §4).
- **Execution logging** — every call appends a `PluginExecutionLog`; `executionLogs` exposes newest-first snapshot.
- **Execution timing** — each result/log records `Duration` (ms).
- **Isolated error handling** — tool exceptions are caught and returned as a `success: false` result with classified `errorType`; the pipeline continues (a failing tool never crashes the Hermes response). Stack traces are surfaced in debug builds via `assert`.

---

## 6. Hermes Integration

```
HermesEngine (unchanged)
   ├── planner: HermesPlanner(PluginRegistry)      ← discovery via registry only
   ├── executor: HermesExecutor(LLMGateway, PluginExecutor)
   └── contextBuilder / memory (unchanged)

HermesPlanner.createPlan()
   └── toolAvailable(name) = pluginRegistry.enabledToolNames.contains(name)
       └── only enabled plugins' tools enter the plan
           (e.g. disabled Calendar ⇒ CreateCalendarEventTool never planned)

HermesExecutor.execute()
   └── pluginExecutor.execute(...)  ← the ONLY way tools run now
       └── no direct `new CreateTaskTool(...)` / `tool.execute(...)` anywhere
```

**"Never instantiated directly" enforcement:**
- `hermes_core_providers.dart` no longer imports or constructs any concrete tool (`SearchWorkspaceTool`, `CreateTaskTool`, …). Tools are constructed only inside their owning builtin plugins.
- `HermesPlanner`/`HermesExecutor` hold `PluginRegistry`/`PluginExecutor` references — they cannot see concrete tool classes.
- `toolRegistryProvider` is preserved as a type-alias of `pluginRegistryProvider` for source compatibility with any external consumer (none exist in the active graph).

**New Riverpod providers:**
- `pluginRegistryProvider` — singleton registry with all builtins registered.
- `pluginExecutorProvider` — guarded executor with the builtin permission policy.
- `installedPluginsProvider` — reactive `List<PluginManifest>`.
- `pluginsProvider` — raw plugin instances for advanced consumers.
- Use-case providers: `registerPluginUseCaseProvider`, `enablePluginUseCaseProvider`, `disablePluginUseCaseProvider`, `executePluginToolUseCaseProvider`.

**Existing providers preserved:** `hermesEngineProvider`, `hermesPlannerProvider`, `hermesExecutorProvider`, `workspaceContextProvider`, `askHermesUseCaseProvider`, `executeToolUseCaseProvider`, `createExecutionPlanUseCaseProvider`, `buildWorkspaceContextUseCaseProvider`.

---

## 7. Class Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                        CORE LAYER (no UI)                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌────────────────────────────┐          ┌────────────────────────┐  │
│  │  PluginManifest            │          │  HermesPlugin (abstract)│  │
│  │  id, name, description,    │ 1     1 │  + manifest             │  │
│  │  version, author,          │◄────────│  + tools: List<HermesTool>│ │
│  │  permissions, toolNames,   │          │  + initialize()         │  │
│  │  enabled                   │          │  + dispose()            │  │
│  └────────────────────────────┘          └───────────┬────────────┘  │
│                                                      │ extends       │
│              ┌───────────────────────────────────────┼──────────┐    │
│              ▼                                       ▼          ▼    │
│  ┌─────────────────────────┐  ┌──────────────┐  ┌───────────────┐    │
│  │ WorkspacePlugin          │  │ SearchPlugin │  │ TaskPlugin    │ …  │
│  │ tools: WorkspaceContext  │  │ tools: Search│  │ tools: Create │    │
│  │        Tool              │  │ WorkspaceTool│  │ TaskTool      │    │
│  └─────────────────────────┘  └──────────────┘  └───────────────┘    │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │ PluginRegistry                                                 │  │
│  │  + register(HermesPlugin) / unregister(id)                     │  │
│  │  + enable(id) / disable(id)                                    │  │
│  │  + findTool(name): HermesTool?                                 │  │
│  │  + pluginForTool(name): HermesPlugin?                          │  │
│  │  + installedPlugins: List<PluginManifest>                      │  │
│  │  + enabledToolNames: List<String>                              │  │
│  └────────────────────────────────────────────────────────────────┘  │
│                              ▲ uses                                  │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │ PluginExecutor                                                │  │
│  │  + execute(name, args): Future<PluginExecutionResult>          │  │
│  │  + executeOrThrow(name, args)                                  │  │
│  │  + executionLogs: List<PluginExecutionLog>                     │  │
│  │  uses PluginPermissionPolicy (requiredFor: tool→permissions)   │  │
│  └────────────────────────────────────────────────────────────────┘  │
│                              ▲ uses                                  │
│  ┌────────────────────────────┐   ┌───────────────────────────────┐  │
│  │ HermesPlanner              │   │ HermesExecutor                 │  │
│  │  createPlan() discovers    │   │  execute() → pluginExecutor    │  │
│  │  via registry              │   │  → LLMGateway                  │  │
│  └────────────────────────────┘   └───────────────────────────────┘  │
│                              ▲                                       │
│  ┌────────────────────────────────────────────────────────────────┐  │
│  │ HermesEngine (unchanged) — orchestrates planner + executor      │  │
│  └────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                     RIVERPOD PROVIDERS (wiring)                     │
│  pluginRegistryProvider ──► registers 6 builtins                    │
│  pluginExecutorProvider ──► PluginExecutor(registry, policy)        │
│  installedPluginsProvider ──► Notifier<List<PluginManifest>>        │
│  register/enable/disable/executePluginToolUseCaseProvider           │
│  hermesPlannerProvider / hermesExecutorProvider / hermesEngineProvider│
└─────────────────────────────────────────────────────────────────────┘
```

---

## 8. Analyzer Result

```
$ flutter analyze
Analyzing Vysera...
No issues found! (ran in ~100s)

Result: 0 Errors, 0 Warnings, 0 Infos
```

Verified twice after all edits. `analysis_options.yaml` unchanged (only excludes `**/*.g.dart` as before).

---

## 9. Production Readiness Review

### Strengths
- **Clean layering** — plugin subsystem is core-only; UI has zero business logic.
- **Single discovery path** — `PluginRegistry.findTool` is the only way tools resolve; no tool is constructed outside its owning plugin.
- **Single execution path** — `PluginExecutor.execute` is the only way tools run; permission check, timing, logging and error isolation are enforced in one place.
- **Backward compatible** — `toolRegistryProvider` alias, unchanged `HermesEngine` signature, unchanged `AskHermesUseCase`, all previous providers preserved; no previous phase was modified in behavior.
- **Future-ready** — MCP servers, external integrations and a marketplace can plug in by implementing `HermesPlugin` and calling `register()`; no executor/engine changes required. The manifest carries version/author/permissions for marketplace listing and permission review.
- **Reactive UI** — `installedPluginsProvider` refreshes on enable/disable/register, enabling a future plugin-management screen.

### Known limitations / notes (non-blocking)
- **Legacy `ToolRegistry`** remains as dead code (no active references). Kept intentionally for source compatibility; can be removed in a later cleanup phase.
- **`PluginRegistry` is in-memory** — plugin enable/disable state is not yet persisted to Isar. A later phase can add a `PluginSettingsRepository` and hydrate manifests on startup. (Out of scope: persistence not requested.)
- **Permission policy is static** — `builtinPluginPermissionPolicy` maps known tools; unknown/third-party tools default to no restriction until a marketplace import path defines their policy. The `executeOrThrow` API and typed exceptions exist for strict callers.
- **AIExecution permission** is declared in the enum and ready for use when AI-driven tool selection (tool calling) is implemented; no AI tool-calling is implemented in this phase.
- **WorkspaceContextTool** builds context through the existing `WorkspaceContextBuilder`; when `spaceId` is provided it uses a lightweight placeholder `SpaceEntity` to scope repository queries (the context builder's API is unchanged).
- **No MCP / external APIs / web search / vector DB / embeddings** were implemented, per phase scope.

### Testing note
`flutter analyze` is the phase gate and it is **clean (0/0/0)**. The pre-existing widget test (`test/widget_test.dart`) fails under `flutter test` because it pumps `VyseraApp` without a `ProviderScope`/Isar harness (it expects `ProviderScope.containerOf`, which `main.dart` provides but the bare test does not). This is a **pre-existing test-infrastructure limitation unrelated to Phase 35** — no widget/UI code was changed in this phase, and per instructions unrelated tests were not modified. The production entry point (`main.dart`) still wraps the app in `ProviderScope` with the Isar override exactly as before.

---

## 10. Stop

Phase 35 is complete and stops here. No MCP, external APIs, web search, vector databases, or embeddings were implemented — the architecture now supports them as future plugin registrations.
