import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/plugin_manifest.dart';
import '../models/plugin_metadata.dart';
import '../plugin_runtime.dart';
import '../usecases/disable_plugin_usecase.dart';
import '../usecases/enable_plugin_usecase.dart';
import '../usecases/inspect_plugin_usecase.dart';
import '../usecases/install_plugin_usecase.dart';
import '../usecases/invoke_plugin_tool_usecase.dart';
import '../usecases/list_plugins_usecase.dart';
import '../usecases/uninstall_plugin_usecase.dart';

/// The foundational Plugin Runtime facade — the single entry point for the
/// Phase 40 plugin subsystem. Standalone (no Hermes dependency) so it stays a
/// clean foundation for future Tool Provider integration.
final pluginRuntimeProvider = Provider<PluginRuntime>((ref) {
  final runtime = PluginRuntime();
  ref.onDispose(runtime.dispose);
  return runtime;
});

/// Reactive snapshot of installed plugin manifests.
final runtimePluginsProvider =
    NotifierProvider<RuntimePluginsNotifier, List<PluginManifest>>(
  RuntimePluginsNotifier.new,
);

class RuntimePluginsNotifier extends Notifier<List<PluginManifest>> {
  @override
  List<PluginManifest> build() {
    return ref.watch(pluginRuntimeProvider).installed;
  }

  void refresh() {
    state = ref.read(pluginRuntimeProvider).installed;
  }
}

/// Reactive snapshot of plugin metadata (lifecycle state, call counts).
final runtimePluginMetadataProvider =
    NotifierProvider<RuntimePluginMetadataNotifier, List<PluginMetadata>>(
  RuntimePluginMetadataNotifier.new,
);

class RuntimePluginMetadataNotifier extends Notifier<List<PluginMetadata>> {
  @override
  List<PluginMetadata> build() {
    return ref.watch(pluginRuntimeProvider).allMetadata;
  }

  void refresh() {
    state = ref.read(pluginRuntimeProvider).allMetadata;
  }
}

// --- Use case providers ---
final installPluginUseCaseProvider = Provider<InstallPluginUseCase>((ref) {
  return InstallPluginUseCase(
    ref.watch(pluginRuntimeProvider),
  )..onChanged = () => ref.read(runtimePluginsProvider.notifier).refresh();
});

final enablePluginUseCaseProvider = Provider<EnablePluginUseCase>((ref) {
  return EnablePluginUseCase(
    ref.watch(pluginRuntimeProvider),
  )..onChanged = () {
      ref.read(runtimePluginsProvider.notifier).refresh();
      ref.read(runtimePluginMetadataProvider.notifier).refresh();
    };
});

final disablePluginUseCaseProvider = Provider<DisablePluginUseCase>((ref) {
  return DisablePluginUseCase(
    ref.watch(pluginRuntimeProvider),
  )..onChanged = () {
      ref.read(runtimePluginsProvider.notifier).refresh();
      ref.read(runtimePluginMetadataProvider.notifier).refresh();
    };
});

final uninstallPluginUseCaseProvider = Provider<UninstallPluginUseCase>((ref) {
  return UninstallPluginUseCase(
    ref.watch(pluginRuntimeProvider),
  )..onChanged = () {
      ref.read(runtimePluginsProvider.notifier).refresh();
      ref.read(runtimePluginMetadataProvider.notifier).refresh();
    };
});

final listPluginsUseCaseProvider = Provider<ListPluginsUseCase>((ref) {
  return ListPluginsUseCase(ref.watch(pluginRuntimeProvider));
});

final inspectPluginUseCaseProvider = Provider<InspectPluginUseCase>((ref) {
  return InspectPluginUseCase(ref.watch(pluginRuntimeProvider));
});

final invokePluginToolUseCaseProvider = Provider<InvokePluginToolUseCase>((ref) {
  return InvokePluginToolUseCase(ref.watch(pluginRuntimeProvider));
});
