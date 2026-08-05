import 'hermes_tool_interface.dart';

class ToolRegistry {
  final Map<String, HermesTool> _tools = {};

  void registerTool(HermesTool tool) {
    _tools[tool.name] = tool;
  }

  HermesTool? getTool(String name) {
    return _tools[name];
  }

  List<HermesTool> getAllTools() {
    return _tools.values.toList();
  }

  Future<dynamic> executeTool(String name, Map<String, dynamic> args) async {
    final tool = getTool(name);
    if (tool == null) {
      throw Exception('Tool not registered: $name');
    }
    return await tool.execute(args);
  }
}
