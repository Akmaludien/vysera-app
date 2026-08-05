import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/today/providers/today_dashboard_providers.dart';
import '../builtin/builtin_plugins.dart';
import '../hermes_plugin.dart';
import '../plugin_executor.dart';
import '../plugin_permission_policy.dart';
import '../plugin_registry.dart';
import '../models/plugin_manifest.dart';
import '../usecases/disable_plugin_usecase.dart';
import '../usecases/enable_plugin_usecase.dart';
import '../usecases/execute_plugin_tool_usecase.dart';
import '../usecases/register_plugin_usecase.dart';

/// Registers every builtin plugin into [registry].
///
/// Kept as a top-level helper so the provider stays declarative and the same
/// registration path can be reused by tests.
void registerBuiltinPlugins(PluginRegistry registry, Ref ref) {
  registry.register(
    WorkspacePlugin(
      spaceRepo: ref.watch(spaceRepoProvider),
      taskRepo: ref.watch(taskRepoProvider),
      noteRepo: ref.watch(noteRepoProvider),
      fileRepo: ref.watch(fileRepoProvider),
      calendarRepo: ref.watch(calendarRepoProvider),
      activityRepo: ref.watch(activityRepoProvider),
      profileRepo: ref.watch(profileRepoProvider),
      conversationRepo: ref.watch(conversationRepoProvider),
    ),
  );
  registry.register(SearchPlugin(searchRepo: ref.watch(searchRepoProvider)));
  registry.register(TaskPlugin(taskRepo: ref.watch(taskRepoProvider)));
  registry.register(NotesPlugin(noteRepo: ref.watch(noteRepoProvider)));
  registry.register(CalendarPlugin(calendarRepo: ref.watch(calendarRepoProvider)));
  registry.register(AnalyticsPlugin(profileRepo: ref.watch(profileRepoProvider)));
}

/// The single source of truth for all installed Hermes plugins.
final pluginRegistryProvider = Provider<PluginRegistry>((ref) {
  final registry = PluginRegistry();
  registerBuiltinPlugins(registry, ref);
  return registry;
});

/// Executes HermesTools exclusively through the plugin system with permission
/// checking, logging, timing and isolated error handling.
final pluginExecutorProvider = Provider<PluginExecutor>((ref) {
  return PluginExecutor(
    registry: ref.watch(pluginRegistryProvider),
    permissionPolicy: builtinPluginPermissionPolicy,
  );
});

/// Reactive snapshot of installed plugin manifests.
///
/// UI and tooling watch this provider; enable/disable/register mutations
/// refresh it through [InstalledPluginsNotifier.refresh] (wired in the use
/// case providers below), so consumers always see the current plugin set.
final installedPluginsProvider =
    NotifierProvider<InstalledPluginsNotifier, List<PluginManifest>>(
  InstalledPluginsNotifier.new,
);

class InstalledPluginsNotifier extends Notifier<List<PluginManifest>> {
  @override
  List<PluginManifest> build() {
    return ref.watch(pluginRegistryProvider).installedPlugins;
  }

  /// Re-reads the manifest list from the registry after a mutation.
  void refresh() {
    state = ref.read(pluginRegistryProvider).installedPlugins;
  }
}

/// Current plugin instances (for advanced consumers that need direct access).
final pluginsProvider = Provider<List<HermesPlugin>>((ref) {
  final registry = ref.watch(pluginRegistryProvider);
  return registry.plugins.values.toList(growable: false);
});

// --- Use case providers ---
final registerPluginUseCaseProvider = Provider<RegisterPluginUseCase>((ref) {
  return RegisterPluginUseCase(
    ref.watch(pluginRegistryProvider),
    onChanged: () => ref.read(installedPluginsProvider.notifier).refresh(),
  );
});

final enablePluginUseCaseProvider = Provider<EnablePluginUseCase>((ref) {
  return EnablePluginUseCase(
    ref.watch(pluginRegistryProvider),
    onChanged: () => ref.read(installedPluginsProvider.notifier).refresh(),
  );
});

final disablePluginUseCaseProvider = Provider<DisablePluginUseCase>((ref) {
  return DisablePluginUseCase(
    ref.watch(pluginRegistryProvider),
    onChanged: () => ref.read(installedPluginsProvider.notifier).refresh(),
  );
});

final executePluginToolUseCaseProvider = Provider<ExecutePluginToolUseCase>((ref) {
  return ExecutePluginToolUseCase(ref.watch(pluginExecutorProvider));
});
