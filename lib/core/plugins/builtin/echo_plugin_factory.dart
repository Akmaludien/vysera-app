import '../models/plugin_manifest.dart';
import '../plugin.dart';
import '../plugin_factory.dart';
import 'echo_plugin.dart';

/// Factory that produces the built-in [EchoPlugin].
///
/// Bound to the plugin id `core.echo`; the [PluginLoader] resolves it by id
/// (falling back to the entry point key `EchoPlugin`).
class EchoPluginFactory extends PluginFactory {
  @override
  String? get pluginId => 'core.echo';

  @override
  String? get entryPoint => 'EchoPlugin';

  @override
  Plugin create(PluginManifest manifest) => EchoPlugin();
}
