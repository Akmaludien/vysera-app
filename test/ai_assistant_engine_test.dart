import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/conversation_entity.dart';
import 'package:vysera/core/domain/entities/space_entity.dart';
import 'package:vysera/core/domain/entities/task_entity.dart';
import 'package:vysera/core/domain/entities/note_entity.dart';
import 'package:vysera/core/hermes/models/hermes_context.dart';
import 'package:vysera/features/ai/engine/ai_workspace_assistant_engine.dart';

/// Behavioral verification for the AI Workspace Assistant Engine.
void main() {
  final now = DateTime(2025, 1, 15, 10, 0);

  HermesContext buildContext() {
    final space = SpaceEntity(
      id: 'spc_1',
      name: 'Q4 Strategy',
      description: 'Strategy space',
      icon: '🚀',
      createdAt: now,
      updatedAt: now,
    );
    return HermesContext(
      activeSpace: space,
      activeTasks: [
        TaskEntity(
          id: 't1',
          title: 'Ship milestone',
          status: TaskStatus.inProgress,
          priority: TaskPriority.high,
          dueDate: '2025-01-20',
          createdAt: now,
          updatedAt: now,
        ),
      ],
      recentNotes: [
        NoteEntity(
          id: 'n1',
          title: 'Architecture Decisions',
          content: 'Clean Architecture',
          tags: const ['architecture'],
          createdAt: now,
          updatedAt: now,
        ),
      ],
      productivitySummary: {'productivityScore': 88, 'activeTasks': 1},
    );
  }

  test('quickActionToTool maps quick actions to plugin tool names', () {
    expect(AIWorkspaceAssistantEngine.quickActionToTool('summarize_notes'), 'SummarizeNotesTool');
    expect(AIWorkspaceAssistantEngine.quickActionToTool('weekly_review'), 'AnalyzeWorkspaceTool');
    expect(AIWorkspaceAssistantEngine.quickActionToTool('analyze_progress'), 'AnalyzeWorkspaceTool');
    expect(AIWorkspaceAssistantEngine.quickActionToTool('create_task'), 'CreateTaskTool');
    expect(AIWorkspaceAssistantEngine.quickActionToTool('free text'), isNull);
  });

  test('AIQuickAction labels match expected UI text', () {
    expect(AIQuickAction.label('summarize_notes'), '📝 Summarize Notes');
    expect(AIQuickAction.label('weekly_review'), '📊 Weekly Review');
    expect(AIQuickAction.label('analyze_progress'), '📈 Analyze Progress');
    expect(AIQuickAction.label('create_task'), '✅ Create Task');
    expect(AIQuickAction.all.length, 4);
  });

  test('buildContextAwarePrompt injects workspace context', () {
    final enriched = AIWorkspaceAssistantEngine.buildContextAwarePrompt(
      'Summarize my workspace',
      buildContext(),
    );

    expect(enriched, contains('Summarize my workspace'));
    expect(enriched, contains('Q4 Strategy'));
    expect(enriched, contains('Ship milestone'));
    expect(enriched, contains('Architecture Decisions'));
    expect(enriched, contains('Productivity Score: 88'));
  });

  test('buildContextAwarePrompt with null context returns raw prompt', () {
    expect(AIWorkspaceAssistantEngine.buildContextAwarePrompt('Hello', null), 'Hello');
  });

  test('buildConversationHistorySummary summarizes messages', () {
    final messages = [
      ChatMessageEntity(
        id: 'm1',
        role: MessageRole.user,
        content: 'Weekly review',
        timestamp: now,
      ),
      ChatMessageEntity(
        id: 'm2',
        role: MessageRole.assistant,
        content: 'Here is your weekly review.',
        executedTool: 'weekly_review',
        timestamp: now,
      ),
    ];

    final summary = AIWorkspaceAssistantEngine.buildConversationHistorySummary(messages);
    expect(summary, contains('Recent conversation:'));
    expect(summary, contains('User: Weekly review'));
    expect(summary, contains('Assistant: Here is your weekly review.'));
  });

  test('buildConversationHistorySummary empty returns notice', () {
    expect(
      AIWorkspaceAssistantEngine.buildConversationHistorySummary(const []),
      'No prior conversation.',
    );
  });
}
