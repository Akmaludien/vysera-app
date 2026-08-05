# VYSERA — Phase 37: MCP Client Integration

**Status:** ✅ Complete
**Analyzer:** `flutter analyze` → **0 Errors / 0 Warnings**
**Scope:** Add a Model Context Protocol (MCP) client layer to Hermes — reusable client framework only. No specific external servers are implemented. External MCP tools become additional Hermes plugins through the existing Plugin System.

---

## 1. Created Files — `lib/core/hermes/mcp/`

### Models (`models/`)
| File | Purpose |
|---|---|
| `mcp_capabilities.dart` | `McpServerCapabilities` — tools/prompts/resources/logging flags |
| `mcp_exception.dart` | `McpException`, `McpConnectionException`, `McpProtocolException`, `McpCapabilityNotFoundException`, `McpNotConnectedException` |
| `mcp_message.dart` | `McpMessage` (JSON-RPC request/response/notification), `McpError` |
| `mcp_prompt.dart` | `McpPrompt`, `McpPromptArgument` |
| `mcp_resource.dart` | `McpResource`, `McpResourceContent`, `McpResourceResult` |
| `mcp_server_definition.dart` | `McpServerDefinition` (+ `stdioServer`/`httpServer` factories) |
| `mcp_session.dart` | `McpSession` + `McpSessionState` lifecycle enum |
| `mcp_tool.dart` | `McpTool` (name, description, JSON-Schema inputSchema) |

### Transport (`transport/`)
| File | Purpose |
|---|---|
| `mcp_transport.dart` | Abstract `McpTransport` (open/send/close/notifications) |
| `stdio_mcp_transport.dart` | JSON-RPC over stdio (child process) — full process lifecycle |
| `http_mcp_transport.dart` | JSON-RPC over HTTP (Streamable HTTP, request/response mode) via dio |
| `mcp_transport_factory.dart` | Creates the right transport from a definition |

### Client (`client/`)
| File | Purpose |
|---|---|
| `mcp_client.dart` | `McpClient` — initialize handshake, capability discovery, invocation, ping, session |

### Server (`server/`)
| File | Purpose |
|---|---|
| `mcp_server_registry.dart` | `McpServerRegistry` — declarative definition catalog |
| `mcp_session_manager.dart` | `McpSessionManager` — session lifecycle (connect/disconnect/connectAll) |

### Plugin bridge (`plugin/`)
| File | Purpose |
|---|---|
| `mcp_plugin_adapter.dart` | `McpHermesTool` (MCP tool → HermesTool) + `McpPlugin` (server → HermesPlugin) |
| `mcp_plugin_factory.dart` | `McpPluginFactory` — builds plugins from definitions |

### Service (`service/`)
| File | Purpose |
|---|---|
| `mcp_service.dart` | `McpService` — facade over registry/sessions/discovery/invocation/bridging |

### Providers (`providers/`) & Use cases (`usecases/`)
| File | Purpose |
|---|---|
| `mcp_providers.dart` | `mcpServerRegistryProvider`, `mcpSessionManagerProvider`, `mcpPluginFactoryProvider`, `mcpServiceProvider`, `mcpServersProvider` (notifier), `mcpSessionsProvider` (notifier), + all use-case providers |
| `register_mcp_server_usecase.dart` | Register definition |
| `unregister_mcp_server_usecase.dart` | Unregister definition |
| `set_mcp_server_enabled_usecase.dart` | Enable/disable definition |
| `connect_mcp_server_usecase.dart` | Connect + initialize |
| `disconnect_mcp_server_usecase.dart` | Disconnect session |
| `discover_mcp_capabilities_usecase.dart` | Discover tools/prompts/resources |
| `call_mcp_tool_usecase.dart` | Invoke `tools/call` |
| `get_mcp_prompt_usecase.dart` | Retrieve `prompts/get` |
| `read_mcp_resource_usecase.dart` | Read `resources/read` |
| `register_mcp_plugin_usecase.dart` | **MCP server → Hermes plugin** integration seam |

### Barrel
| File | Purpose |
|---|---|
| `mcp.dart` | Exports the whole subsystem |

---

## 2. Architecture

```
lib/core/hermes/mcp/
├── models/        → capabilities, message, tool, prompt, resource, server definition, session, exceptions
├── transport/     → abstract McpTransport + StdioMcpTransport + HttpMcpTransport + factory
├── client/        → McpClient (official MCP handshake + method calls)
├── server/        → McpServerRegistry (definitions) + McpSessionManager (session lifecycle)
├── plugin/        → McpPlugin / McpHermesTool bridge + McpPluginFactory
├── service/       → McpService facade
├── providers/     → Riverpod wiring
├── usecases/      → application-layer entry points
└── mcp.dart       → barrel export
```

**Modular transports.** `McpTransport` is the abstraction; stdio and HTTP are two implementations selected by `McpTransportFactory`. Adding a new transport (e.g. SSE streaming) only extends the factory — the client never knows which transport it is on.

**SOLID:**
- **S** — registry (catalog), session manager (lifecycle), client (protocol), adapter (bridge) each one job.
- **O** — new transports/servers/capabilities are additive.
- **L** — `McpClient` depends on `McpTransport`; `McpService` is the facade consumers depend on.
- **I** — small interfaces; the plugin bridge exposes only `HermesPlugin`/`HermesTool`.
- **D** — session manager depends on transport factory (injectable); `RegisterMcpPluginUseCase` depends on abstractions.

---

## 3. MCP Client Flow (official MCP architecture)

```
Register definition (McpServerRegistry)            [declarative, no I/O]
        │
        ▼
McpSessionManager.connect(serverId)
        │  transport = McpTransportFactory.create(definition)
        ▼
McpClient.connect()
        │  1. initialize            → negotiate protocolVersion, exchange clientInfo/serverInfo,
        │                             receive ServerCapabilities
        │  2. capabilities stored on McpSession (tools/prompts/resources flags)
        ▼
McpClient.listTools() / listPrompts() / listResources()   [capability discovery]
        │
        ▼
McpClient.callTool() / getPrompt() / readResource()        [invocation]
        │
        ▼
McpSessionManager.disconnect(serverId) → transport.close() [session teardown]
```

**Session lifecycle states:** `idle → connecting → connected → disconnected | failed`. The manager tracks one session per server id; reconnects return the live session.

---

## 4. Hermes Integration — MCP Tools Become Plugins

The integration point is `RegisterMcpPluginUseCase`:

```
MCP server definition
        │
        ▼  sessionManager.connect(serverId)  +  client.listTools()
        ▼
McpPlugin (HermesPlugin)  ── tools ──►  List<McpHermesTool> (HermesTool)
        │                                      │
        ▼                                      ▼  execute() → client.callTool(name, args)
PluginRegistry.register(plugin)   ──►   PluginExecutor.execute(...)
```

- Tool names are **namespaced** (`<serverId>_<toolName>`) so MCP tools cannot collide with builtin tools in the flat registry namespace.
- The `PluginExecutor` runs MCP tools exactly like builtin tools (permission-checked, timed, logged, isolated errors) — it has **no idea** it's talking to MCP.
- The `HermesPlanner` discovers tools via `pluginRegistry.enabledToolNames`, so an MCP tool registered as a plugin is automatically visible to planning — **no planner changes needed**.
- `McpPlugin.initialize()` connects the session (warm-up); `dispose()` disconnects it.

This preserves Clean Architecture: the MCP layer is a client framework; the plugin system remains the single tool-discovery/execution boundary.

---

## 5. Capability Discovery & Invocation

| Operation | MCP method | Client API | Use case |
|---|---|---|---|
| Initialize | `initialize` | `connect()` | `ConnectMcpServerUseCase` |
| List tools | `tools/list` | `listTools()` | `DiscoverMcpCapabilitiesUseCase` |
| List prompts | `prompts/list` | `listPrompts()` | `DiscoverMcpCapabilitiesUseCase` |
| List resources | `resources/list` | `listResources()` | `DiscoverMcpCapabilitiesUseCase` |
| Invoke tool | `tools/call` | `callTool()` | `CallMcpToolUseCase` |
| Get prompt | `prompts/get` | `getPrompt()` | `GetMcpPromptUseCase` |
| Read resource | `resources/read` | `readResource()` | `ReadMcpResourceUseCase` |
| Ping | `ping` | `ping()` | — |
| Disconnect | — | `close()` | `DisconnectMcpServerUseCase` |

Each invocation validates the capability was advertised (`McpCapabilityNotFoundException` otherwise).

---

## 6. Providers & Use Cases

**Providers (`mcp_providers.dart`):**
- `mcpServerRegistryProvider` — definition catalog
- `mcpSessionManagerProvider` — session lifecycle
- `mcpPluginFactoryProvider` — plugin bridge factory
- `mcpServiceProvider` — facade
- `mcpServersProvider` (Notifier) — reactive server definitions
- `mcpSessionsProvider` (Notifier) — reactive live sessions
- 9 use-case providers

**Use cases (Clean Architecture, no UI logic):**
Register / Unregister / SetEnabled / Connect / Disconnect / Discover / CallTool / GetPrompt / ReadResource / **RegisterMcpPlugin**

---

## 7. Class Diagram

```
┌────────────────────────────────────────────────────────────────────────┐
│                         MCP CLIENT SUBSYSTEM                           │
├────────────────────────────────────────────────────────────────────────┤
│  McpServerDefinition (id, transportType, command|url, env, headers)    │
│  McpServerRegistry  ── catalog of definitions (register/unregister)    │
│                                                                        │
│  McpTransportFactory ──► McpTransport ◄── StdioMcpTransport           │
│                                 ▲          HttpMcpTransport            │
│                                 │                                      │
│  McpSessionManager ──► McpClient (handshake, discovery, invocation)    │
│        │  owns McpSession (state machine)                              │
│        ▼                                                               │
│  McpPlugin (HermesPlugin) ── tools ──► McpHermesTool (HermesTool)      │
│        │                                    │                          │
│        ▼                                    ▼                          │
│  PluginRegistry.register ──► PluginExecutor.execute ──► client.callTool│
│                                                                        │
│  McpService (facade) ── used by providers & use cases                  │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 8. Analyzer Result

```
$ flutter analyze
Analyzing Vysera...
No issues found! (ran in ~96s)

Result: 0 Errors, 0 Warnings, 0 Infos
```

Verified after every fix round. `analysis_options.yaml` unchanged.

---

## 9. Behavioral Verification (ad-hoc)

A temporary verification script (imported real source by file URI, run with the project package config, then deleted) drove the MCP client through a fake in-memory transport:

```
ok: client starts disconnected
ok: client connected after initialize
ok: initialize handshake performed once
ok: server advertises tools capability
ok: server name captured from handshake
ok: tools/list discovery works
ok: tools/call invocation returns content
ok: call dispatched to transport
ok: server registered in catalog
ok: catalog lists one server
ok: MCP server registered as Hermes plugin
ok: MCP tool namespaced & enabled
ok: plugin executor runs MCP tool successfully
ok: MCP result payload returned
ok: session disconnected after teardown
ALL 15 CHECKS PASSED
```

This caught and fixed a real type bug: `McpServerCapabilities.fromJson` did a strict `as Map<String, dynamic>` cast which failed on `Map<dynamic, dynamic>` from `jsonDecode`; now it checks `is Map`.

---

## 10. Production Readiness Review

### Strengths
- **Official MCP architecture** — initialize handshake, capability discovery, `tools/call`/`prompts/get`/`resources/read`, JSON-RPC message model, session lifecycle.
- **Modular transports** — stdio fully implemented (process spawn/kill, pending-request timeout), HTTP-ready (dio, request/response; streaming deferred).
- **Plugin system integration** — MCP tools are first-class Hermes plugins; registry/executor/planner untouched.
- **Clean Architecture & SOLID** — core-only, facade-based, dependency-injected transports.
- **No external servers implemented** — reusable client framework only, per spec.
- **Namespaced tools** — no collisions in the flat registry namespace.
- **Reactive providers** — UI/tooling can watch server definitions and live sessions.

### Known limitations / notes (non-blocking)
- **HTTP streaming deferred** — the HTTP transport handles request/response JSON-RPC; SSE event-streaming and 202-Accepted progress handling are future work (the `notifications` stream is wired for it).
- **No persistence** — server definitions are in-memory; persistence is out of scope.
- **No specific external servers** — implementing real MCP servers (filesystem, GitHub, etc.) is future work, as instructed.
- **stdio process lifecycle** — spawn on connect, kill on close, 30s request timeout. In a mobile context stdio servers are unusual; the framework is transport-agnostic so HTTP/SSE can be used instead.
- **Not implemented (future-ready only):** streaming SSE transport, MCP marketplace UI, server definition persistence, multi-server orchestration.

---

## 11. Stop

Phase 37 is complete and stops here. The MCP client framework is integrated so external tools become additional Hermes plugins through the existing Plugin System, verified by `flutter analyze` (0/0/0) and a 15-check behavioral verification, and documented in this report.
