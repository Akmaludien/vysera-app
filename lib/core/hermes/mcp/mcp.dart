/// Hermes MCP Client (Phase 37).
///
/// A Model Context Protocol client layer: models, transports (stdio + HTTP),
/// client, server registry, session manager, plugin bridge, service,
/// providers and use cases. External MCP servers are NOT implemented — this is
/// the reusable client framework only.
library;

export 'client/mcp_client.dart';
export 'models/mcp_capabilities.dart';
export 'models/mcp_exception.dart';
export 'models/mcp_message.dart';
export 'models/mcp_prompt.dart';
export 'models/mcp_resource.dart';
export 'models/mcp_server_definition.dart';
export 'models/mcp_session.dart';
export 'models/mcp_tool.dart';
export 'plugin/mcp_plugin_adapter.dart';
export 'plugin/mcp_plugin_factory.dart';
export 'providers/mcp_providers.dart';
export 'server/mcp_server_registry.dart';
export 'server/mcp_session_manager.dart';
export 'service/mcp_service.dart';
export 'transport/http_mcp_transport.dart';
export 'transport/mcp_transport.dart';
export 'transport/mcp_transport_factory.dart';
export 'transport/stdio_mcp_transport.dart';
export 'usecases/call_mcp_tool_usecase.dart';
export 'usecases/connect_mcp_server_usecase.dart';
export 'usecases/disconnect_mcp_server_usecase.dart';
export 'usecases/discover_mcp_capabilities_usecase.dart';
export 'usecases/get_mcp_prompt_usecase.dart';
export 'usecases/read_mcp_resource_usecase.dart';
export 'usecases/register_mcp_plugin_usecase.dart';
export 'usecases/register_mcp_server_usecase.dart';
export 'usecases/set_mcp_server_enabled_usecase.dart';
export 'usecases/unregister_mcp_server_usecase.dart';
