import '../../contracts/ai_tool_contract.dart';

class LLMToolCallingEngine {
  final Map<String, AITool> _registeredTools = {};

  void registerTool(AITool tool) {
    _registeredTools[tool.name] = tool;
  }

  List<Map<String, dynamic>> getToolDeclarations() {
    return _registeredTools.values.map((t) {
      return {
        'name': t.name,
        'description': t.description,
        'parameters': t.parametersSchema,
      };
    }).toList();
  }

  Future<Map<String, dynamic>> invokeTool({
    required String toolName,
    required Map<String, dynamic> arguments,
  }) async {
    final tool = _registeredTools[toolName];
    if (tool == null) {
      return {
        'success': false,
        'error': 'Tool $toolName not registered',
      };
    }

    try {
      final result = await tool.execute(arguments);
      return {
        'success': true,
        'toolName': toolName,
        'result': result,
      };
    } catch (e) {
      return {
        'success': false,
        'toolName': toolName,
        'error': e.toString(),
      };
    }
  }
}
