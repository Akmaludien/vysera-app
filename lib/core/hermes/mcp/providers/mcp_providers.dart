import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../plugins/providers/plugin_providers.dart';
import '../models/mcp_server_definition.dart';
import '../models/mcp_session.dart';
import '../plugin/mcp_plugin_factory.dart';
import '../server/mcp_server_registry.dart';
import '../server/mcp_session_manager.dart';
import '../service/mcp_service.dart';
import '../usecases/call_mcp_tool_usecase.dart';
import '../usecases/connect_mcp_server_usecase.dart';
import '../usecases/disconnect_mcp_server_usecase.dart';
import '../usecases/discover_mcp_capabilities_usecase.dart';
import '../usecases/get_mcp_prompt_usecase.dart';
import '../usecases/read_mcp_resource_usecase.dart';
import '../usecases/register_mcp_plugin_usecase.dart';
import '../usecases/register_mcp_server_usecase.dart';
import '../usecases/set_mcp_server_enabled_usecase.dart';
import '../usecases/unregister_mcp_server_usecase.dart';

/// Catalog of MCP server definitions (declarative; no connections).
final mcpServerRegistryProvider = Provider<McpServerRegistry>((ref) {
  return McpServerRegistry();
});

/// Owns the lifecycle of MCP client sessions.
final mcpSessionManagerProvider = Provider<McpSessionManager>((ref) {
  return McpSessionManager(registry: ref.watch(mcpServerRegistryProvider));
});

/// Builds HermesPlugin bridges from MCP server definitions.
final mcpPluginFactoryProvider = Provider<McpPluginFactory>((ref) {
  return McpPluginFactory(ref.watch(mcpSessionManagerProvider));
});

/// Facade over the MCP client subsystem.
final mcpServiceProvider = Provider<McpService>((ref) {
  return McpService(
    registry: ref.watch(mcpServerRegistryProvider),
    sessionManager: ref.watch(mcpSessionManagerProvider),
    pluginFactory: ref.watch(mcpPluginFactoryProvider),
  );
});

/// Reactive list of registered MCP server definitions.
final mcpServersProvider = NotifierProvider<McpServersNotifier, List<McpServerDefinition>>(
  McpServersNotifier.new,
);

class McpServersNotifier extends Notifier<List<McpServerDefinition>> {
  @override
  List<McpServerDefinition> build() {
    return ref.watch(mcpServerRegistryProvider).all;
  }

  void refresh() {
    state = ref.read(mcpServerRegistryProvider).all;
  }
}

/// Reactive map of live MCP sessions (server id → session).
final mcpSessionsProvider = NotifierProvider<McpSessionsNotifier, Map<String, McpSession>>(
  McpSessionsNotifier.new,
);

class McpSessionsNotifier extends Notifier<Map<String, McpSession>> {
  @override
  Map<String, McpSession> build() {
    final sessions = ref.watch(mcpSessionManagerProvider).sessions;
    return {for (final s in sessions) s.definition.id: s};
  }

  void refresh() {
    final sessions = ref.read(mcpSessionManagerProvider).sessions;
    state = {for (final s in sessions) s.definition.id: s};
  }
}

// --- Use case providers ---

final registerMcpServerUseCaseProvider = Provider<RegisterMcpServerUseCase>((ref) {
  return RegisterMcpServerUseCase(ref.watch(mcpServerRegistryProvider));
});

final unregisterMcpServerUseCaseProvider = Provider<UnregisterMcpServerUseCase>((ref) {
  return UnregisterMcpServerUseCase(ref.watch(mcpServerRegistryProvider));
});

final setMcpServerEnabledUseCaseProvider = Provider<SetMcpServerEnabledUseCase>((ref) {
  return SetMcpServerEnabledUseCase(ref.watch(mcpServerRegistryProvider));
});

final connectMcpServerUseCaseProvider = Provider<ConnectMcpServerUseCase>((ref) {
  return ConnectMcpServerUseCase(ref.watch(mcpSessionManagerProvider));
});

final disconnectMcpServerUseCaseProvider = Provider<DisconnectMcpServerUseCase>((ref) {
  return DisconnectMcpServerUseCase(ref.watch(mcpSessionManagerProvider));
});

final discoverMcpCapabilitiesUseCaseProvider =
    Provider<DiscoverMcpCapabilitiesUseCase>((ref) {
  return DiscoverMcpCapabilitiesUseCase(ref.watch(mcpSessionManagerProvider));
});

final callMcpToolUseCaseProvider = Provider<CallMcpToolUseCase>((ref) {
  return CallMcpToolUseCase(ref.watch(mcpSessionManagerProvider));
});

final getMcpPromptUseCaseProvider = Provider<GetMcpPromptUseCase>((ref) {
  return GetMcpPromptUseCase(ref.watch(mcpSessionManagerProvider));
});

final readMcpResourceUseCaseProvider = Provider<ReadMcpResourceUseCase>((ref) {
  return ReadMcpResourceUseCase(ref.watch(mcpSessionManagerProvider));
});

final registerMcpPluginUseCaseProvider = Provider<RegisterMcpPluginUseCase>((ref) {
  return RegisterMcpPluginUseCase(
    mcpRegistry: ref.watch(mcpServerRegistryProvider),
    sessionManager: ref.watch(mcpSessionManagerProvider),
    pluginRegistry: ref.watch(pluginRegistryProvider),
  );
});
