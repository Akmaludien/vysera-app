import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/contracts/ai_tool_contract.dart';
import 'package:vysera/core/contracts/plugin_contract.dart';
import 'package:vysera/core/services/ai/llm_tool_calling_engine.dart';
import 'package:vysera/core/services/ai/plugin_tool_adapter.dart';

class MockCalculatorTool implements AITool {
  @override
  String get name => 'calculate';

  @override
  String get description => 'Evaluate mathematical expressions';

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'expression': {'type': 'string'}
    }
  };

  @override
  Future<Map<String, dynamic>> execute(Map<String, dynamic> arguments) async {
    return {'result': 42};
  }
}

class MockSamplePlugin implements IPlugin {
  @override
  String get id => 'notes_exporter';
  @override
  String get name => 'Notes Exporter Plugin';
  @override
  String get version => '1.0.0';
  @override
  String get description => 'Export notes to PDF';

  @override
  Future<void> onEnable() async {}
  @override
  Future<void> onDisable() async {}

  @override
  Future<Map<String, dynamic>> execute(String action, Map<String, dynamic> payload) async {
    return {'exported': true, 'action': action};
  }
}

void main() {
  group('Phase 86-100 LLM Tool Calling Engine Unit Tests', () {
    late LLMToolCallingEngine engine;
    late MockCalculatorTool mockTool;

    setUp(() {
      engine = LLMToolCallingEngine();
      mockTool = MockCalculatorTool();
      engine.registerTool(mockTool);
    });

    test('LLMToolCallingEngine registers tool and generates schema declaration', () {
      final declarations = engine.getToolDeclarations();
      expect(declarations.length, equals(1));
      expect(declarations.first['name'], equals('calculate'));
    });

    test('LLMToolCallingEngine invokes registered tool successfully', () async {
      final result = await engine.invokeTool(
        toolName: 'calculate',
        arguments: {'expression': '6 * 7'},
      );

      expect(result['success'], equals(true));
      expect(result['result']['result'], equals(42));
    });

    test('PluginToolAdapter adapts IPlugin to AITool contract', () async {
      final plugin = MockSamplePlugin();
      final adapter = PluginToolAdapter(plugin);

      expect(adapter.name, equals('plugin_notes_exporter'));
      final result = await adapter.execute({'action': 'export_pdf'});
      expect(result['exported'], equals(true));
    });
  });
}
