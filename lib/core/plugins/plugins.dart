/// Vysera Foundational Plugin Runtime (Phase 40).
///
/// A standalone plugin runtime under `lib/core/plugins` as the foundation for
/// internal plugins. Provides models (manifest, metadata, capability,
/// permission, context, exception, lifecycle state), a loader, a registry, a
/// manager (validation, dependency checking, duplicate detection, lifecycle),
/// and a facade implementing the [ToolProvider] interface so Hermes can later
/// use plugins as a tool source. Local/offline only — no marketplace, no
/// download, no remote repository.
library;

export 'builtin/echo_plugin.dart';
export 'builtin/echo_plugin_factory.dart';
export 'plugin.dart';
export 'plugin_factory.dart';
export 'plugin_loader.dart';
export 'plugin_manager.dart';
export 'plugin_registry.dart';
export 'plugin_runtime.dart';
export 'plugin_tool.dart';
export 'tool_provider.dart';

export 'models/plugin_capability.dart';
export 'models/plugin_context.dart';
export 'models/plugin_exception.dart';
export 'models/plugin_lifecycle_state.dart';
export 'models/plugin_manifest.dart';
export 'models/plugin_metadata.dart';
export 'models/plugin_permission.dart';
