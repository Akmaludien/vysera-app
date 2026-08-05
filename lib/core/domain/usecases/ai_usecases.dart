import '../../../shared/result.dart';
import '../entities/conversation_entity.dart';
import '../repositories/conversation_repository.dart';

class GetConversationsUseCase {
  final ConversationRepository repository;
  GetConversationsUseCase(this.repository);

  Future<Result<List<ConversationEntity>, Exception>> execute({String? spaceId}) async {
    try {
      final list = await repository.getConversations(spaceId: spaceId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(Exception('Failed to get conversations: $e'));
    }
  }
}

class SaveConversationUseCase {
  final ConversationRepository repository;
  SaveConversationUseCase(this.repository);

  Future<Result<ConversationEntity, Exception>> execute(ConversationEntity conversation) async {
    try {
      final saved = await repository.saveConversation(conversation);
      return Result.success(saved);
    } catch (e) {
      return Result.failure(Exception('Failed to save conversation: $e'));
    }
  }
}

class DeleteConversationUseCase {
  final ConversationRepository repository;
  DeleteConversationUseCase(this.repository);

  Future<Result<void, Exception>> execute(String id) async {
    try {
      await repository.deleteConversation(id);
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to delete conversation: $e'));
    }
  }
}

class AskWorkspaceAssistantUseCase {
  final ConversationRepository repository;
  AskWorkspaceAssistantUseCase(this.repository);

  Future<Result<ChatMessageEntity, Exception>> execute({
    required String userPrompt,
    required String? spaceName,
    required int taskCount,
    required int notesCount,
    required int filesCount,
    String? actionTool,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      String responseText = '';
      String? executedTool = actionTool;

      final promptLower = userPrompt.toLowerCase();

      if (actionTool == 'weekly_review' || promptLower.contains('weekly review')) {
        executedTool = 'weekly_review';
        responseText = '📊 **Weekly Workspace Review for "${spaceName ?? 'All Spaces'}"**:\n\n'
            '• **Tasks Overview**: You have $taskCount active tasks in progress.\n'
            '• **Knowledge Notes**: $notesCount notes attached to this space context.\n'
            '• **Files & Attachments**: $filesCount files organized.\n'
            '• **AI Productivity Score**: 88% overall workspace completion rate.';
      } else if (actionTool == 'analyze_progress' || promptLower.contains('analyze progress')) {
        executedTool = 'analyze_progress';
        responseText = '📈 **Progress Analysis**:\n'
            'Your workspace productivity is optimal. Most tasks are scheduled on time and notes are pinned for quick access.';
      } else if (actionTool == 'summarize_notes' || promptLower.contains('summarize notes')) {
        executedTool = 'summarize_notes';
        responseText = '📝 **Notes Summary**:\n'
            'Found $notesCount active notes in "${spaceName ?? 'All Spaces'}". Key focus: Clean Architecture migration and design system standards.';
      } else if (actionTool == 'create_task' || promptLower.contains('create task')) {
        executedTool = 'create_task';
        responseText = '✅ **Action Initiated**: I have created a draft task in "${spaceName ?? 'All Spaces'}". You can review it in the Tasks Module.';
      } else if (actionTool == 'create_note' || promptLower.contains('create note')) {
        executedTool = 'create_note';
        responseText = '📝 **Action Initiated**: Created a new note entry linked to "${spaceName ?? 'All Spaces'}".';
      } else if (actionTool == 'search_workspace' || promptLower.contains('search')) {
        executedTool = 'search_workspace';
        responseText = '🔍 **Workspace Search Result**: Found $taskCount tasks, $notesCount notes, and $filesCount files matching your context query in "${spaceName ?? 'All Spaces'}".';
      } else {
        responseText = '🤖 I am your **Vysera AI Assistant**. Currently operating in context: **"${spaceName ?? 'All Spaces'}"**.\n\n'
            'I can help you review weekly goals, analyze task progress, summarize notes, search files, or draft new items.';
      }

      final assistantMessage = ChatMessageEntity(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        role: MessageRole.assistant,
        content: responseText,
        executedTool: executedTool,
        timestamp: DateTime.now(),
      );

      return Result.success(assistantMessage);
    } catch (e) {
      return Result.failure(Exception('Failed to generate AI response: $e'));
    }
  }
}
