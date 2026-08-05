abstract class IPlugin {
  String get id;
  String get name;
  String get version;
  String get description;

  Future<void> onEnable();
  Future<void> onDisable();
  Future<Map<String, dynamic>> execute(String action, Map<String, dynamic> payload);
}
