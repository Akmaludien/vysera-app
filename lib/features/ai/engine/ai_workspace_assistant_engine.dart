import '../../../core/domain/entities/conversation_entity.dart';
import '../../../core/hermes/models/hermes_context.dart';

/// Quick actions offered by the AI Assistant Hub (Web MVP parity).
class AIQuickAction {
  static const String summarizeNotes = 'summarize_notes';
  static const String weeklyReview = 'weekly_review';
  static const String analyzeProgress = 'analyze_progress';
  static const String createTask = 'create_task';

  static const List<String> all = [
    summarizeNotes,
    weeklyReview,
    analyzeProgress,
    createTask,
  ];

  static String label(String action) {
    switch (action) {
      case summarizeNotes:
        return '📝 Summarize Notes';
      case weeklyReview:
        return '📊 Weekly Review';
      case analyzeProgress:
        return '📈 Analyze Progress';
      case createTask:
        return '✅ Create Task';
      default:
        return action;
    }
  }
}

/// Prompt History entry — a previously sent prompt the user can re-run.
class PromptHistoryEntry {
  final String prompt;
  final DateTime timestamp;

  const PromptHistoryEntry({required this.prompt, required this.timestamp});
}

/// AI Workspace Assistant Engine (feature-level).
///
/// This is a pure orchestration layer that:
/// 1. Builds an enriched prompt by injecting the [HermesContext] (Workspace
///    Context Injection) — Active Space, tasks, notes, files, calendar,
///    activities, productivity summary.
/// 2. Resolves the quick-action tool id (for the Plugin Runtime placeholder).
/// 3. Delegates the actual response generation to the existing
///    `AskWorkspaceAssistantUseCase` abstraction (deterministic/mock path —
///    **no external AI provider is connected**; BYO API comes later in the
///    AI Runtime Integration phase).
///
/// No repository or architecture is created — it only composes existing
/// domain use cases and services.
class AIWorkspaceAssistantEngine {
  /// Enriches the raw user prompt with workspace context.
  static String buildContextAwarePrompt(String userPrompt, HermesContext? context) {
    if (context == null) return userPrompt;

    final buffer = StringBuffer();
    buffer.writeln(userPrompt);
    buffer.writeln('\n--- Workspace Context ---');

    final space = context.activeSpace;
    buffer.writeln('Active Space: ${space != null ? '${space.icon} ${space.name}' : 'All Spaces'}');

    if (context.activeTasks.isNotEmpty) {
      buffer.writeln('Active Tasks (${context.activeTasks.length}): ${context.activeTasks.take(5).map((t) => t.title).join('; ')}');
    }
    if (context.recentNotes.isNotEmpty) {
      buffer.writeln('Recent Notes (${context.recentNotes.length}): ${context.recentNotes.take(5).map((n) => n.title).join('; ')}');
    }
    if (context.recentFiles.isNotEmpty) {
      buffer.writeln('Files (${context.recentFiles.length}): ${context.recentFiles.take(5).map((f) => f.name).join('; ')}');
    }
    if (context.upcomingEvents.isNotEmpty) {
      buffer.writeln('Upcoming Events (${context.upcomingEvents.length}): ${context.upcomingEvents.take(5).map((e) => e.title).join('; ')}');
    }
    if (context.productivitySummary.isNotEmpty) {
      final score = context.productivitySummary['productivityScore'] ?? 'N/A';
      buffer.writeln('Productivity Score: $score');
    }

    return buffer.toString();
  }

  /// Maps a quick action id to the matching plugin tool name (for the
  /// Plugin Runtime placeholder). Returns null for free-form prompts.
  static String? quickActionToTool(String? action) {
    switch (action) {
      case AIQuickAction.summarizeNotes:
        return 'SummarizeNotesTool';
      case AIQuickAction.weeklyReview:
        return 'AnalyzeWorkspaceTool';
      case AIQuickAction.analyzeProgress:
        return 'AnalyzeWorkspaceTool';
      case AIQuickAction.createTask:
        return 'CreateTaskTool';
      default:
        return null;
    }
  }

  /// Summarizes the conversation history into a compact context string.
  static String buildConversationHistorySummary(List<ChatMessageEntity> messages, {int max = 6}) {
    if (messages.isEmpty) return 'No prior conversation.';
    final recent = messages.length > max ? messages.sublist(messages.length - max) : messages;
    final buffer = StringBuffer();
    buffer.writeln('Recent conversation:');
    for (final m in recent) {
      final role = m.role == MessageRole.user ? 'User' : 'Assistant';
      final content = m.content.length > 120 ? '${m.content.substring(0, 120)}...' : m.content;
      buffer.writeln('• $role: $content');
    }
    return buffer.toString();
  }
}
