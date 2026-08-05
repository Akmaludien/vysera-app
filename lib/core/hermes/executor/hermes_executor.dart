import '../../ai/models/ai_request.dart';
import '../../ai/network/gateway/llm_gateway.dart';
import '../models/execution_plan.dart';
import '../models/hermes_context.dart';
import '../models/hermes_response.dart';
import '../plugins/plugin_executor.dart';

import '../memory/models/memory_entry.dart';

class HermesExecutor {
  final LLMGateway gateway;
  final PluginExecutor pluginExecutor;

  HermesExecutor({
    required this.gateway,
    required this.pluginExecutor,
  });

  Future<HermesResponse> execute({
    required String prompt,
    required ExecutionPlan plan,
    required HermesContext context,
    List<MemoryEntry> memories = const [],
    String? knowledgeContext,
  }) async {
    final startTime = DateTime.now();
    final toolLogs = <Map<String, dynamic>>[];
    final toolOutputsBuffer = StringBuffer();

    // Step 1: Execute required tools exclusively through the plugin executor.
    // The executor performs permission checking, timing, logging and isolated
    // error handling; results are inspected instead of throwing.
    for (final step in plan.executionSteps) {
      step.status = 'in_progress';
      final result = await pluginExecutor.execute(step.action, step.params);
      if (result.success) {
        step.status = 'completed';
        step.result = result.data;

        toolLogs.add({
          'tool': step.action,
          'status': 'success',
          'output': result.data,
          'pluginId': result.pluginId,
          'durationMs': result.duration.inMilliseconds,
        });

        toolOutputsBuffer.writeln('\n[Tool Output (${step.action})]: ${result.data}');
      } else {
        step.status = 'failed';
        toolLogs.add({
          'tool': step.action,
          'status': 'error',
          'error': result.error,
          'errorType': result.errorType.name,
          'pluginId': result.pluginId,
        });
        toolOutputsBuffer.writeln(
          '\n[Tool Error (${step.action})]: ${result.error} '
          '(${result.errorType.name})',
        );
      }
    }

    final memoriesBuffer = StringBuffer();
    if (memories.isNotEmpty) {
      memoriesBuffer.writeln('\n=== RELEVANT HISTORICAL MEMORIES ===');
      for (final m in memories) {
        memoriesBuffer.writeln('• [${m.type.name}] ${m.title}: ${m.content}');
      }
    }

    // Step 2: Combine system prompt, workspace context, memories, knowledge
    // graph context, and tool outputs
    final systemPrompt = '''
You are Hermes, the central AI brain of Vysera Personal Life OS.
You are helpful, precise, context-aware, and executive.

${context.toPromptContext()}
${knowledgeContext != null && knowledgeContext.isNotEmpty ? '\n$knowledgeContext' : ''}
${memoriesBuffer.isNotEmpty ? memoriesBuffer.toString() : ''}
${toolOutputsBuffer.isNotEmpty ? '\n=== EXECUTED TOOL OUTPUTS ===\n$toolOutputsBuffer' : ''}
''';

    final request = AIRequest(
      prompt: prompt,
      systemPrompt: systemPrompt,
      metadata: {
        'provider': plan.provider,
        'model': plan.model,
      },
    );

    // Step 3: Dispatch to LLMGateway
    final aiResponse = await gateway.generate(
      request,
      preferredProvider: plan.provider,
    );

    final latency = DateTime.now().difference(startTime);

    return HermesResponse(
      text: aiResponse.text,
      executionPlan: plan,
      executedToolLogs: toolLogs,
      latency: latency,
      tokensUsed: aiResponse.usage.totalTokens,
      provider: aiResponse.provider.name,
      model: aiResponse.model,
    );
  }
}
