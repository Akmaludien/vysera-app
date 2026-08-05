# VYSERA — Phase 40: Foundational Plugin Runtime

**Status:** ✅ Complete
**Analyzer:** `flutter analyze` → **0 Errors / 0 Warnings**
**Scope:** Build a standalone Plugin Runtime at `lib/core/plugins` as the foundation for internal plugins — models, loader, registry, manager, lifecycle, and a `ToolProvider` interface so Hermes can later consume plugins as a tool source. Local/offline only: **no marketplace, no download, no remote repository.** Phase 39 features remain fully operational.

---

## 1. Created Files — `lib/core/plugins/`

### Models (`models/`)
| File | Purpose |
|---|---|
| `plugin_manifest.dart` | Foundational manifest: id, name, version, author, capabilities, permissions, **dependencies**, **conflicts**, entryPoint, runtime |
| `plugin_metadata.dart` | Live runtime metadata: lifecycle state, install/load/enable/disable timestamps, lastError, callCount |
| `plugin_capability.dart` | Named/typed capability a plugin advertises |
| `plugin_permission.dart` | Foundational permission tokens (domain + system) |
| `plugin_context.dart` | Execution context passed to lifecycle hooks and tools |
| `plugin_exception.dart` | Typed exceptions (not found, duplicate, validation, dependency, conflict, state, lifecycle, load) |
| `plugin_lifecycle_state.dart` | `installed → loaded → initialized → enabled ⇄ disabled → unloaded → uninstalled` + `error` |

### Core
| File | Purpose |
|---|---|
| `plugin.dart` | Abstract `Plugin` base (manifest, tools, lifecycle hooks) |
| `plugin_tool.dart` | `PluginTool` — callable tool contract (name, description, params, execute) |
| `plugin_factory.dart` | `PluginFactory` — constructs plugin instances from manifests |
| `plugin_loader.dart` | `PluginLoader` — offline load via registered factories |
| `plugin_registry.dart` | `PluginRegistry` — register/unregister/lookup/list |
| `plugin_manager.dart` | `PluginManager` — validation, dependency checking, duplicate detection, lifecycle |
| `plugin_runtime.dart` | `PluginRuntime` — facade implementing `ToolProvider` |
| `tool_provider.dart` | `ToolProvider` interface (Hermes can later consume plugins as tools) |

### Builtin example
| File | Purpose |
|---|---|
| `builtin/echo_plugin.dart` | `EchoPlugin` (`core.echo`) — foundational example plugin (echo/add tools) |
| `builtin/echo_plugin_factory.dart` | Factory for EchoPlugin |

### Providers & use cases
| File | Purpose |
|---|---|
| `providers/plugin_runtime_providers.dart` | `pluginRuntimeProvider`, `runtimePluginsProvider`, `runtimePluginMetadataProvider` + 7 use-case providers |
| `usecases/install_plugin_usecase.dart` | Install |
| `usecases/enable_plugin_usecase.dart` | Enable |
| `usecases/disable_plugin_usecase.dart` | Disable |
| `usecases/uninstall_plugin_usecase.dart` | Uninstall |
| `usecases/list_plugins_usecase.dart` | List |
| `usecases/inspect_plugin_usecase.dart` | Inspect metadata |
| `usecases/invoke_plugin_tool_usecase.dart` | Invoke namespaced tool |
| `plugins.dart` | Barrel export |

**No existing files modified.** Phase 40 is fully additive and standalone.

---

## 2. Architecture

```
lib/core/plugins/
├── models/          → manifest, metadata, capability, permission, context, exception, lifecycle state
├── plugin.dart      → abstract Plugin base (lifecycle hooks)
├── plugin_tool.dart → PluginTool contract
├── plugin_factory.dart
├── plugin_loader.dart
├── plugin_registry.dart
├── plugin_manager.dart
├── plugin_runtime.dart → facade (implements ToolProvider)
├── tool_provider.dart → interface for future Hermes tool integration
├── builtin/         → EchoPlugin + factory (example)
├── providers/       → Riverpod wiring
├── usecases/        → application-layer entry points
└── plugins.dart     → barrel export
```

**SOLID:**
- **S** — loader (construction), registry (state store), manager (policy/lifecycle), runtime (facade) each one job.
- **O** — new plugins/factories/capabilities are additive.
- **L** — runtime depends on registry/loader/manager abstractions; consumers depend on `PluginRuntime` / `ToolProvider`.
- **I** — small interfaces (`Plugin`, `PluginFactory`, `ToolProvider`).
- **D** — dependencies constructor-injected (runtime owns registry+loader+manager).

**Zero business logic in UI.** All logic under `lib/core/plugins/`.

---

## 3. Lifecycle State Machine

```
                 install            load             initialize          enable
  (absent) ───────────► installed ────────► loaded ────────► initialized ────────► enabled
                                                                                        │
                    uninstall ◄───── unloaded ◄───── (onUnload) ◄────────── disabled ◄──┘
                       │                 ▲
                       └─────────────────┘
        any failed hook ──► error
```

| Transition | Hook | Guard |
|---|---|---|
| `install` | — | manifest validation + duplicate detection |
| `load` | — (via factory) | state ∈ {installed, unloaded} |
| `initialize` | `onInitialize` | state == loaded |
| `enable` | `onEnable` | deps installed+enabled, no conflicts; state ∈ {initialized, disabled} (auto load+init if needed) |
| `disable` | `onDisable` | state == enabled |
| `unload` | `onUnload` | any loaded state; instance released, manifest retained |
| `uninstall` | `onUnload` (best-effort) | any state; removed entirely |

---

## 4. PluginManager Responsibilities

- **Manifest validation** — id format, non-empty name/author, semver version, no duplicate capability ids, no self-dependency → `PluginManifestValidationException`.
- **Dependency checking** — a plugin can only be enabled when all declared dependencies are installed **and** enabled → `PluginDependencyException`.
- **Conflict checking** — a plugin cannot be enabled if a conflicting plugin is installed and enabled → `PluginConflictException`.
- **Duplicate detection** — `install` of an existing id → `PluginDuplicateRuntimeException`.
- **Lifecycle management** — drives the full state machine; any failed hook lands the plugin in `error` with `lastError` recorded, and rethrows a typed `PluginLifecycleException`.

---

## 5. PluginRegistry

- `register(manifest)` / `unregister(pluginId)` — install/uninstall state store.
- `attachInstance` / `detachInstance` — instance + tool index management.
- `lookup` — `manifest(id)`, `metadata(id)`, `instance(id)`, `pluginForTool(toolName)`.
- `list` — `manifests`, `allMetadata`, `enabledManifests`, `manifestsInState`, `manifestsWithCapability`.

---

## 6. PluginLoader & PluginFactory

- `PluginLoader.registerFactory(factory)` — index by `pluginId` or `entryPoint`.
- `load(manifest)` — resolve factory → construct instance → verify id match.
- **Offline only** — no marketplace / download / remote repository. Factories are registered in-process.

---

## 7. ToolProvider Interface (future Hermes integration)

```dart
abstract class ToolProvider {
  List<PluginTool> get tools;                    // from enabled plugins, namespaced pluginId.toolName
  Future<dynamic> invokeTool(String name, Map args);
  bool hasTool(String toolName);
}
```

`PluginRuntime implements ToolProvider` — Hermes can later map `PluginTool` into its own tool registry via this interface. **Phase 40 does not wire Hermes to it** (per scope).

---

## 8. Behavioral Verification (ad-hoc, then removed)

A temporary pure-Dart script (imported real source by file URI, then deleted) drove the runtime end-to-end:

```
ok: factory resolvable by id
ok: plugin installed
ok: state is installed after install
ok: duplicate install rejected
ok: invalid manifest rejected by validation
ok: state is loaded after load
ok: state is initialized
ok: state is enabled
ok: isEnabled true when enabled
ok: runtime exposes 2 namespaced tools
ok: hasTool finds namespaced echo
ok: invoke echo tool works
ok: invoke add tool works
ok: call count tracked
ok: state is disabled
ok: isEnabled false when disabled
ok: invoking tool on disabled plugin throws
ok: no tools exposed while disabled
ok: state is unloaded
ok: instance released after unload
ok: plugin can be re-enabled after unload
ok: dependent plugin installed
ok: missing dependency blocks enable
ok: disabled dependency blocks dependent enable
ok: dependent enabled once dependency is enabled
ok: conflicting plugin blocks enable
ok: plugin uninstalled
ok: registry lists remaining plugins
ok: manifest lookup by id
ok: tool→plugin lookup
ok: failing initialize throws lifecycle exception
ok: failed plugin lands in error state
ok: error recorded in metadata
ok: runtime disposed (no plugins left)
ALL 34 CHECKS PASSED
```

This verification **caught and fixed 3 real bugs**:
1. **Namespaced tool lookup with dotted plugin ids** — `core.echo.echo` was split on the first dot; fixed by stripping the known owner-prefix.
2. **Lifecycle transition gaps** — `enable` now accepts `disabled`/`unloaded`; `load` accepts `unloaded` (re-load after unload).
3. **Typed lifecycle exceptions** — hook failures now wrapped in `PluginLifecycleException` (and plugin lands in `error` with `lastError`).

---

## 9. Analyzer Result

```
$ flutter analyze
Analyzing Vysera...
No issues found! (ran in ~14s)

Result: 0 Errors, 0 Warnings, 0 Infos
```

Verified after every fix round. `analysis_options.yaml` unchanged.

---

## 10. Backward Compatibility & Phase 39

- **No existing file was modified.** Phase 40 is a new standalone subsystem under `lib/core/plugins/`.
- Phase 35 Hermes plugin system (`lib/core/hermes/plugins/`) is untouched — the two plugin systems are independent.
- Phase 39 multi-agent (and Phases 35–38) continue to work; `flutter analyze` over the whole project is clean.
- The `ToolProvider` interface is *prepared* but not wired into Hermes yet (future phase).

---

## 11. Known Limitations / Notes (non-blocking)

- **Offline only** — no marketplace, download, or remote repository by design (Phase 40 scope).
- **In-memory** — plugin state is in-memory; persistence of installed plugins across restarts is future work.
- **No hot reload / dynamic code loading** — plugins are compiled-in and constructed via factories; no runtime code download.
- **Hermes not yet consuming plugins as tools** — the `ToolProvider` interface is the prepared seam; a future phase will adapt `PluginTool` → Hermes tool.

---

## 12. Stop

Phase 40 is complete and stops here. The Foundational Plugin Runtime is implemented under `lib/core/plugins/`, verified by `flutter analyze` (0/0/0) and a 34-check behavioral verification (removed after), and documented in this report.
