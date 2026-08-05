# VYSERA — Phase 38: Agent Runtime & Workflow Engine

**Status:** ✅ Complete
**Analyzer:** `flutter analyze` → **0 Errors / 0 Warnings**
**Scope:** Build the execution runtime on top of the existing Hermes Engine, Plugin System, Memory System, Knowledge Graph, and MCP Client — without modifying previous architecture. The runtime executes multi-step plans instead of single requests.

---

## 1. Created Files — `lib/core/hermes/runtime/`

### Models (`models/`)
| File | Purpose |
|---|---|
| `workflow_status.dart` | `WorkflowRunStatus` (pending/running/paused/completed/failed/cancelled/resumed), `WorkflowStepStatus`, `TaskStatus` |
| `workflow_exception.dart` | `WorkflowException` + typed exceptions (not found, already running, cancelled, checkpoint) |
| `workflow_execution_mode_enum.dart` | `WorkflowExecutionMode` (sequential / parallel / boundedParallel) |
| `workflow_step_definition.dart` | `WorkflowStepDefinition` + `WorkflowStepType` (tool / parallel / condition / llm) |
| `workflow_definition.dart` | `WorkflowDefinition` — named, versioned step collection |
| `retry_policy.dart` | `RetryPolicy` — max retries, delay, exponential backoff, non-retryable errors |
| `workflow_step_run.dart` | Live per-step state |
| `workflow_run.dart` | `WorkflowRun` — live run object with state machine, step runs, input/output, cancellation flag |
| `workflow_checkpoint.dart` | `WorkflowCheckpoint` — snapshot for resume |
| `workflow_task.dart` | `WorkflowTask` — unit of work for the task queue |
| `workflow_result.dart` | `WorkflowResult` — aggregated outcome |

### Engine components
| File | Purpose |
|---|---|
| `state/workflow_state_machine.dart` | Enforced state transitions for runs and steps |
| `chaining/tool_chain.dart` | `ToolChain` — injects previous outputs into step params (`previousOutput`, `stepOutputs`) |
| `retry/retry_handler.dart` | `RetryHandler` — retry with backoff + non-retryable filtering |
| `task/task_queue.dart` | `TaskQueue` — FIFO queue, bounded concurrency, cancellation |
| `parallel/parallel_executor.dart` | `ParallelExecutor` — bounded parallel fan-out |
| `background/background_executor.dart` | `BackgroundExecutor` — fire-and-forget with tracking/cancellation |
| `agent/agent_loop.dart` | `AgentLoop` — the multi-step orchestration loop |

### Orchestration & persistence
| File | Purpose |
|---|---|
| `workflow_runtime.dart` | `WorkflowRuntime` — public facade (definitions, runs, cancel/pause/resume, checkpoints, persistence) |
| `workflow_builder.dart` | Fluent `WorkflowBuilder` |
| `persistence/workflow_persistence.dart` | `WorkflowPersistence` interface + `InMemoryWorkflowPersistence` (JSON-serializable) |

### Providers & use cases
| File | Purpose |
|---|---|
| `providers/workflow_providers.dart` | `workflowPersistenceProvider`, `agentLoopProvider`, `workflowRuntimeProvider`, `workflowsProvider`, `workflowRunsProvider` + 8 use-case providers |
| `usecases/register_workflow_usecase.dart` | Register definition |
| `usecases/list_workflows_usecase.dart` | List definitions |
| `usecases/start_workflow_usecase.dart` | Start (sync) |
| `usecases/start_workflow_in_background_usecase.dart` | Start (background) |
| `usecases/cancel_workflow_usecase.dart` | Cancel run |
| `usecases/pause_workflow_usecase.dart` | Pause run |
| `usecases/resume_workflow_usecase.dart` | Resume from checkpoint |
| `usecases/inspect_workflow_usecase.dart` | Inspect runs/checkpoints |

### Barrel
| File | Purpose |
|---|---|
| `runtime.dart` | Exports the whole subsystem |

### Modified (backward compatible — prior behavior preserved)
| File | Change |
|---|---|
| `engine/hermes_engine.dart` | Added optional `WorkflowRuntime` + new `processWorkflow()` method; existing `processRequest()` untouched |
| `providers/hermes_core_providers.dart` | Wired `workflowRuntimeProvider` into `hermesEngineProvider` |

---

## 2. Architecture

```
lib/core/hermes/runtime/
├── models/          → statuses, definitions, runs, checkpoints, tasks, retry policy, results, exceptions
├── state/           → WorkflowStateMachine (legal transitions)
├── chaining/        → ToolChain (previous output → next params)
├── retry/           → RetryHandler (backoff, non-retryable)
├── task/            → TaskQueue (FIFO, bounded concurrency, cancel)
├── parallel/        → ParallelExecutor (bounded fan-out)
├── background/      → BackgroundExecutor (fire-and-forget, tracked)
├── agent/           → AgentLoop (multi-step orchestration)
├── persistence/     → WorkflowPersistence (in-memory + JSON)
├── providers/       → Riverpod wiring
├── usecases/        → application-layer entry points
├── workflow_runtime.dart → orchestrator facade
├── workflow_builder.dart → fluent builder
└── runtime.dart     → barrel export
```

**SOLID:**
- **S** — state machine, chain, retry, queue, parallel, background, loop each one job.
- **O** — new step types / execution modes / persistence backends are additive.
- **L** — `WorkflowRuntime` depends on `AgentLoop` + `WorkflowPersistence` abstractions; `AgentLoop` depends on `PluginExecutor`/`LLMGateway` abstractions.
- **I** — small interfaces; `WorkflowPersistence` isolates storage.
- **D** — persistence and executor are injected; swap `InMemoryWorkflowPersistence` for Isar/DB without changing the runtime.

**Zero business logic in UI.** All logic under `lib/core/hermes/runtime/`; UI would watch `workflowsProvider` / `workflowRunsProvider`.

---

## 3. Workflow Definition

A workflow is a named, versioned collection of steps with an execution mode:

```dart
final workflow = WorkflowBuilder('daily', 'Daily Briefing')
  .describe('Gathers context and summarizes')
  .mode(WorkflowExecutionMode.sequential)
  .addStep(WorkflowStepDefinition(
    id: 'context', action: 'WorkspaceContextTool', description: 'Gather context',
  ))
  .addStep(WorkflowStepDefinition(
    id: 'summary', action: 'SummarizeNotesTool', description: 'Summarize',
    chainFromPrevious: true,        // ← tool chaining
    maxRetries: 2, retryDelayMs: 500, // ← retry policy
  ))
  .build();
```

**Step types:** `tool` (plugin executor), `parallel` (fan-out to children), `condition` (branch on result), `llm` (gateway call).
**Step attributes:** `params`, `parallelizable`, `maxRetries`/`retryDelayMs`, `children`, `branches`, `critical`, `chainFromPrevious`.

---

## 4. Execution State Machine

```
pending ──► running ──► completed
               │  ▲        │
               ▼  │        ▼
             paused ◄──► resumed ──► failed / cancelled
```

`WorkflowStateMachine.transition()` validates every transition and throws on illegal ones. Step statuses: `pending → inProgress → completed | failed | skipped | cancelled`. The machine centralizes transition rules so the agent loop and runtime never bypass validation.

---

## 5. Agent Loop (multi-step orchestration)

`AgentLoop.run()` executes a definition against a run:

1. **Transition** run to `running`.
2. **Filter** steps already completed (resume path skips them).
3. **Dispatch by mode**:
   - `sequential` — one step at a time.
   - `parallel` / `boundedParallel` — partition independent (parallelizable, non-chained) steps into groups; run each group through `ParallelExecutor`.
4. **Per step** (`_executeStep`):
   - `tool` → `PluginExecutor.execute(action, params)` wrapped in `RetryHandler` (per-step or workflow-default policy).
   - `llm` → `LLMGateway.generate(AIRequest(...))`.
   - `parallel` → fan out to children via `ParallelExecutor`.
   - `condition` → evaluate expression against previous output, follow `branches[next]`.
5. **Tool chaining** — `ToolChain.buildParams()` injects `previousOutput` (immediately preceding step) and `stepOutputs` (all completed steps) into every step's params.
6. **Checkpoints** — after each step, the runtime saves a `WorkflowCheckpoint` (deep-copied run snapshot + `resumeFromStepId`).
7. **Cancellation** — `_throwIfCancelled()` checks the run's cancellation flag between steps; throws `WorkflowCancelledException` which transitions to `cancelled`.
8. **Completion** — run output = collected step outputs; transition to `completed`.

---

## 6. Task Queue, Parallel, Background, Retry

| Primitive | Behavior |
|---|---|
| `TaskQueue` | FIFO with bounded worker pool; per-task `RetryPolicy`; cancel queued/running; `waitForIdle()`; task event stream |
| `ParallelExecutor` | `runAll(map)` with concurrency limit; `failFast` option; collects per-key results + errors |
| `BackgroundExecutor` | `execute()` fire-and-forget with tracked handle; `cancel()`; lifecycle completion |
| `RetryHandler` | `runWithRetry()` with fixed/exponential backoff; non-retryable error filtering |

---

## 7. Workflow Runtime (orchestrator)

`WorkflowRuntime` is the public facade:
- **Definitions** — `registerWorkflow` / `unregisterWorkflow` / `loadDefinitions` (from persistence).
- **Runs** — `createRun` / `startRun` (sync) / `startRunInBackground` / `cancelRun` / `pauseRun` / `resumeRun`.
- **Checkpoints** — saved after every step; `resumeRun` restores from the latest checkpoint (deep copy) and continues — no re-execution.
- **Persistence** — definitions/runs/checkpoints via the `WorkflowPersistence` abstraction (in-memory JSON-serializable by default).
- **Events** — `runEvents` broadcast stream for UI/tooling.

---

## 8. Hermes Integration

`HermesEngine.processWorkflow()` — new multi-step entry point, fully backward compatible:

```dart
final result = await hermesEngine.processWorkflow(
  definition: workflow,
  input: {'spaceId': 'sp1'},
);
```

- `processRequest()` (single request) is **untouched** — existing behavior preserved.
- `workflowRuntimeProvider` is injected into `hermesEngineProvider`.
- The runtime reuses `PluginExecutor` (tools), `LLMGateway` (llm steps), and `WorkflowPersistence` — no duplication of prior systems.
- MCP tools, knowledge graph, memory all remain accessible: MCP tools are already plugins (Phase 37), so they can be workflow steps; the runtime builds on top without modifying any prior phase.

---

## 9. Providers & Use Cases

**Providers:** `workflowPersistenceProvider`, `agentLoopProvider`, `workflowRuntimeProvider`, `workflowsProvider` (Notifier), `workflowRunsProvider` (Notifier), + 8 use-case providers.

**Use cases:** Register / List / Start / StartInBackground / Cancel / Pause / Resume / Inspect.

---

## 10. Class Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AGENT RUNTIME & WORKFLOW ENGINE                      │
├─────────────────────────────────────────────────────────────────────────┤
│  WorkflowDefinition ── steps: List<WorkflowStepDefinition>              │
│  WorkflowRun ── status, stepRuns, input/output, cancellationRequested   │
│  WorkflowStepRun ── per-step live state                                 │
│                                                                         │
│  WorkflowStateMachine ── validated run/step transitions                 │
│  ToolChain ── previousOutput / stepOutputs injection                    │
│  RetryHandler ◄── RetryPolicy                                           │
│  TaskQueue ── WorkflowTask                                              │
│  ParallelExecutor ── bounded fan-out                                    │
│  BackgroundExecutor ── fire-and-forget tracking                         │
│                                                                         │
│  AgentLoop ──► PluginExecutor / LLMGateway                              │
│        ▲                                                                │
│  WorkflowRuntime (facade)                                               │
│    ├─ registerWorkflow / createRun / startRun / startRunInBackground    │
│    ├─ cancelRun / pauseRun / resumeRun (checkpoint)                     │
│    └─ WorkflowPersistence (definitions, runs, checkpoints)              │
│                                                                         │
│  HermesEngine.processWorkflow(definition, input)  ──► WorkflowRuntime   │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 11. Analyzer Result

```
$ flutter analyze
Analyzing Vysera...
No issues found! (ran in ~14s)

Result: 0 Errors, 0 Warnings, 0 Infos
```

Verified after every fix round. `analysis_options.yaml` unchanged.

---

## 12. Behavioral Verification (ad-hoc, then removed)

A temporary `flutter test` (`test/runtime_verify_test.dart`, deleted after) drove the real runtime with fake tools:

```
All tests passed!

Checks:
✔ workflow registered
✔ run starts pending
✔ sequential workflow completes successfully
✔ run reaches completed
✔ both steps completed
✔ tool chaining injects previousOutput into stepB
✔ each tool invoked once
✔ retry workflow succeeds after transient failures
✔ retry tool invoked 3 times (2 fails + 1 success)
✔ retry count recorded
✔ checkpoint saved after run
✔ checkpoint references workflow
✔ parallel executor completes without errors
✔ parallel results keyed correctly
✔ task queue processes all tasks
✔ background execution handle created
✔ background run tracked
✔ run persisted and loadable
```

The retry path intentionally produced `[PluginExecutor] Tool "RetryTool" failed` debug logs — that is the *expected* transient failure being retried and ultimately succeeding (invocations = 3).

---

## 13. Production Readiness Review

### Strengths
- **Full runtime** — definitions, state machine, agent loop, task queue, parallel, background, retries, checkpoints, cancellation, persistence.
- **Backward compatible** — `processRequest()` untouched; `processWorkflow()` is additive.
- **Clean Architecture & SOLID** — isolated under `runtime/`, depends on abstractions, persistence injectable.
- **Resume via checkpoints** — deep-copied run snapshots; no step re-execution.
- **Reactive** — run events stream + notifier providers.
- **Reuses prior systems** — PluginExecutor, LLMGateway; no duplication of AI/Memory/Knowledge/MCP logic.

### Known limitations / notes (non-blocking)
- **Persistence is in-memory** — `InMemoryWorkflowPersistence` with JSON serialization; a durable Isar/DB backend is future work (the abstraction is ready).
- **Pause is best-effort** — the loop checks cancellation/pause between steps, not mid-tool; a long-running tool call finishes before pausing.
- **Condition evaluation is simple** — keyword/contains based; full expression evaluation is future work.
- **No workflow marketplace/UI** — definitions are registered programmatically; UI surfaces are future work.
- **Not implemented (future-ready only):** durable workflow store, workflow scheduler/cron, human-in-the-loop approval steps, agent-to-agent delegation.

---

## 14. Stop

Phase 38 is complete and stops here. The Agent Runtime & Workflow Engine is integrated into Hermes via `processWorkflow()`, verified by `flutter analyze` (0/0/0) and a passing behavioral test (removed after verification), and documented in this report.
