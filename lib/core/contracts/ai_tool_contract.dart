abstract class AITool {
  String get name;
  String get description;
  Map<String, dynamic> get parametersSchema;

  Future<Map<String, dynamic>> execute(Map<String, dynamic> arguments);
}
