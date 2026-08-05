# VYSERA — Phase 18: Tasks Module (Full Implementation)

**Status:** ✅ Complete
**Analyzer:** `flutter analyze` → **0 Errors / 0 Warnings**
**Scope:** Full Tasks Module in Flutter using Clean Architecture and Riverpod — CRUD, subtask checklist, priority (Low/Medium/High/Urgent), status (Todo/In Progress/Done), due date, filters, realtime search, grouping, Active Space filtering, responsive layout, integrated with shared widgets, Design System, App Shell, GoRouter, and `activeSpaceProvider`. **No new repository created** — reuses the existing Isar `TaskRepository`.

---

## 1. Files Created / Modified

### Created
| File | Purpose |
|---|---|
| `lib/features/tasks/screens/tasks_list_screen.dart` | Full tasks list screen (list + kanban + grouped + master-detail) |
| `lib/features/tasks/screens/task_detail_screen.dart` | Full task detail screen (subtask checklist, edit/delete, status/priority changes) |

### Modified (backward compatible)
| File | Change |
|---|---|
| `lib/features/tasks/providers/tasks_providers.dart` | Added `TaskGroupBy` enum, `groupBy` + `selectedTaskId` to `TasksState`, `groupedTasks` getter, `taskById`, `setGroupBy`, `selectTask`, `setTaskStatus`, `addSubtask`, `removeSubtask` to `TasksNotifier` |
| `lib/core/router/app_router.dart` | `/tasks` → `TasksListScreen`; added `/task-detail` route + `taskDetail` constant |

### Already present (reused, not recreated)
- `UpdateTaskUseCase` / `DeleteTaskUseCase` — `lib/core/domain/usecases/task_usecases.dart`
- `TaskEntity`, `TaskStatus`, `TaskPriority`, `SubtaskItem` — `lib/core/domain/entities/task_entity.dart`
- `TaskRepository` — `lib/core/domain/repositories/task_repository.dart` (Isar-backed)
- `createTaskUseCaseProvider` / `updateTaskUseCaseProvider` / `deleteTaskUseCaseProvider` / `getTasksUseCaseProvider` / `taskRepoProvider` — existing providers

> **Note:** The pre-existing `lib/features/tasks/screens/tasks_screen.dart` (old `TasksScreen`) was **left in place** for backward compatibility; it is no longer referenced by the router.

---

## 2. Architecture (Clean Architecture)

```
Presentation (features/tasks)
  ├── screens/tasks_list_screen.dart   → ConsumerWidget
  ├── screens/task_detail_screen.dart  → ConsumerWidget
  └── providers/tasks_providers.dart   → StateNotifier<TasksState> + Riverpod providers

Domain (core/domain) — unchanged
  ├── entities/task_entity.dart
  ├── usecases/task_usecases.dart
  └── repositories/task_repository.dart

Data (core/data/local/isar) — unchanged
  └── repositories/isar_task_repository.dart
```

- **No business logic in UI** — screens call notifier methods; notifier calls use cases; use cases call repository.
- **No new repository** — reuses the existing Isar `TaskRepository` via `taskRepoProvider`.
- **No shared component modified** — `lib/shared/` untouched.

---

## 3. Features Implemented

### CRUD
- **Create** — `createTask()` via `CreateTaskUseCase` (dialog with title/description/priority/status/due date/subtasks).
- **Read** — `loadTasks()` via `GetTasksUseCase` (filtered by `activeSpaceProvider`).
- **Update** — `updateTask()` via `UpdateTaskUseCase` (edit dialog + inline status/priority change).
- **Delete** — `deleteTask()` via `DeleteTaskUseCase` (confirmation dialog + toast).

### Subtask checklist
- `toggleSubtask()` — checkbox toggles a subtask's completed state.
- `addSubtask()` — add a new subtask (detail screen inline row).
- `removeSubtask()` — remove a subtask (detail screen).
- Progress bar (`VyseraProgressBar`) + `n/total` counter on cards and detail.

### Priority (Low, Medium, High, Urgent)
- `TaskPriority` enum with badge color mapping (neutral/primary/warning/danger).
- Filter chips: All / Urgent / High / Medium / Low.

### Status (Todo, In Progress, Done)
- `TaskStatus` enum with badge mapping (neutral/warning/success).
- Filter chips: All / Todo / In Progress / Done.
- Kanban board columns (Todo / In Progress / Completed) on desktop/tablet.
- Inline status dropdown on detail screen.

### Due date
- Text field in create/edit dialog (`YYYY-MM-DD` or `Today`/`Tomorrow`).
- Badge on cards + detail.
- Sort by due date option.

### Filter status & filter priority
- `selectedStatusFilter` and `selectedPriorityFilter` chips, combined with search.

### Search realtime
- `VyseraSearchField` → `setSearchQuery()` on every keystroke → `filteredTasks` filters by title + description.

### Grouping sederhana
- `TaskGroupBy { none, status, priority }` dropdown.
- `groupedTasks` getter → map of group label → tasks.
- Grouped sections rendered with `VyseraSectionCard`.

### Active Space filtering
- `ref.listen(activeSpaceProvider, ...)` → reloads tasks when space changes.
- `loadTasks(spaceId: activeSpace?.id)` → filters by active space.

### Dialog create/edit
- `VyseraGenericModal` with `StatefulBuilder` — title, description, priority dropdown, status dropdown, due date, subtask list editor.

### Delete confirmation
- `VyseraDeleteDialog.show(...)`.

### Toast feedback
- `VyseraToastService.show(...)` — success/info/warning.

### Empty state
- `VyseraEmptyState` when no tasks match filters, with CTA to create.

### Skeleton loading
- `VyseraSkeletonLoader` while `isLoading` and no tasks loaded.

### Responsive layout (Desktop/Tablet/Mobile)
- `Breakpoints.isMobile(context)` → mobile single-column; desktop/tablet master-detail (list + detail panel) or kanban.
- `AdaptivePadding` for responsive spacing.

### Integration
- **Shared widgets** — `VyseraCard`, `VyseraButton`, `VyseraIconButton`, `VyseraBadge`, `VyseraChip`, `VyseraSearchField`, `VyseraTextField`, `VyseraDropdown`, `VyseraCheckbox`, `VyseraProgressBar`, `VyseraSectionCard`, `VyseraSkeletonLoader`, `VyseraEmptyState`, `VyseraErrorState`, `VyseraDeleteDialog`, `VyseraGenericModal`, `VyseraToastService`, `VyseraDivider`, `AdaptivePadding`, `Breakpoints`.
- **Design System** — via `Theme.of(context)` + shared widgets.
- **App Shell** — routed under `VyseraAppShell` (ShellRoute).
- **GoRouter** — `/tasks` list + `/task-detail?id=` detail.
- **activeSpaceProvider** — reactive space filter.

---

## 4. Routing

```dart
// lib/core/router/app_router.dart
static const String tasks = '/tasks';
static const String taskDetail = '/task-detail';

GoRoute(path: tasks, pageBuilder: ... TasksListScreen()),
GoRoute(path: taskDetail, pageBuilder: ... TaskDetailScreen(taskId: id)),
```

Both routes live inside the existing `ShellRoute` so the App Shell (sidebar/bottom nav) remains intact.

---

## 5. TasksState & TasksNotifier (providers)

`TasksState` fields:
- `tasks`, `viewMode` (`kanban`/`list`), `searchQuery`,
- `selectedStatusFilter` (`all`/`todo`/`in_progress`/`completed`),
- `selectedPriorityFilter` (`all`/`urgent`/`high`/`medium`/`low`),
- `sortBy` (`newest`/`priority`/`due_date`), `groupBy` (`TaskGroupBy`),
- `selectedTaskId`, `isLoading`, `error`.

`TasksNotifier` methods:
- `loadTasks()`, `setViewMode()`, `setSearchQuery()`, `setStatusFilter()`, `setPriorityFilter()`, `setSortBy()`, `setGroupBy()`, `selectTask()`,
- `createTask()`, `updateTask()`, `toggleTaskStatus()`, `setTaskStatus()`,
- `toggleSubtask()`, `addSubtask()`, `removeSubtask()`, `deleteTask()`.

---

## 6. Analyzer Result

```
$ flutter analyze
Analyzing Vysera...
No issues found!

Result: 0 Errors, 0 Warnings, 0 Infos
```

---

## 7. Backward Compatibility

- **No existing API/architecture changed.** Added fields/methods to `TasksState`/`TasksNotifier` are additive (old fields retained).
- `UpdateTaskUseCase` / `DeleteTaskUseCase` were already present and are now fully exercised.
- Old `TasksScreen` left intact (unreferenced, backward-compatible).
- All other modules (Phases 35–40) untouched; whole-project analyze clean.
- No new repository, no shared-component modifications.

---

## 8. Stop

Phase 18 is complete and stops here.
