import '../../ai/models/ai_provider.dart';
import '../models/execution_plan.dart';
import '../plugins/plugin_registry.dart';

class HermesPlanner {
  final PluginRegistry pluginRegistry;

  HermesPlanner(this.pluginRegistry);

  ExecutionPlan createPlan({
    required String prompt,
    AIProvider preferredProvider = AIProvider.openai,
    String preferredModel = 'gpt-4o',
  }) {
    final lowerPrompt = prompt.toLowerCase();
    final requiredTools = <String>[];
    ReasoningMode mode = ReasoningMode.direct;

    // Tools are discovered exclusively through the plugin registry. A tool is
    // only added to the plan when its owning plugin is registered and enabled.
    bool toolAvailable(String name) =>
        pluginRegistry.enabledToolNames.contains(name);

    if (lowerPrompt.contains('search') ||
        lowerPrompt.contains('find') ||
        lowerPrompt.contains('cari')) {
      if (toolAvailable('SearchWorkspaceTool')) {
        requiredTools.add('SearchWorkspaceTool');
        mode = ReasoningMode.toolAssisted;
      }
    }
    if (lowerPrompt.contains('create task') ||
        lowerPrompt.contains('buat task') ||
        lowerPrompt.contains('tambah task')) {
      if (toolAvailable('CreateTaskTool')) {
        requiredTools.add('CreateTaskTool');
        mode = ReasoningMode.toolAssisted;
      }
    }
    if (lowerPrompt.contains('create note') ||
        lowerPrompt.contains('buat note') ||
        lowerPrompt.contains('tambah catatan')) {
      if (toolAvailable('CreateNoteTool')) {
        requiredTools.add('CreateNoteTool');
        mode = ReasoningMode.toolAssisted;
      }
    }
    if (lowerPrompt.contains('event') ||
        lowerPrompt.contains('meeting') ||
        lowerPrompt.contains('jadwal')) {
      if (toolAvailable('CreateCalendarEventTool')) {
        requiredTools.add('CreateCalendarEventTool');
        mode = ReasoningMode.toolAssisted;
      }
    }
    if (lowerPrompt.contains('summary') ||
        lowerPrompt.contains('summarize') ||
        lowerPrompt.contains('ringkaskan')) {
      if (toolAvailable('SummarizeNotesTool')) {
        requiredTools.add('SummarizeNotesTool');
        mode = ReasoningMode.toolAssisted;
      }
    }
    if (lowerPrompt.contains('analyze') ||
        lowerPrompt.contains('health') ||
        lowerPrompt.contains('analisis')) {
      if (toolAvailable('AnalyzeWorkspaceTool')) {
        requiredTools.add('AnalyzeWorkspaceTool');
        mode = ReasoningMode.toolAssisted;
      }
    }

    if (requiredTools.length > 1) {
      mode = ReasoningMode.multiStepPlan;
    }

    final steps = <ExecutionStep>[];
    for (int i = 0; i < requiredTools.length; i++) {
      steps.add(
        ExecutionStep(
          stepIndex: i + 1,
          action: requiredTools[i],
          description: 'Execute tool ${requiredTools[i]} for prompt context',
          params: {'query': prompt},
        ),
      );
    }

    return ExecutionPlan(
      objective: prompt,
      requiredTools: requiredTools,
      requiredContext: ['ActiveSpace', 'Tasks', 'Notes', 'Calendar'],
      provider: preferredProvider,
      model: preferredModel,
      reasoningMode: mode,
      executionSteps: steps,
    );
  }
}
