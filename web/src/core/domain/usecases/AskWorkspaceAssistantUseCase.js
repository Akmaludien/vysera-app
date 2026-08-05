import { UseCase } from '../UseCase.js';
import { WorkspaceContextBuilder } from '../services/WorkspaceContextBuilder.js';
import { PromptBuilderService } from '../services/PromptBuilderService.js';
import { ConversationEntity } from '../entities/ConversationEntity.js';
import { localStorageConversationRepository } from '../../data/LocalStorageConversationRepository.js';
import { SearchUseCase } from './SearchUseCase.js';
import { CreateTaskUseCase } from './TaskUseCases.js';
import { CreateNoteUseCase } from './NoteUseCases.js';
import { localStorageSearchRepository } from '../../data/LocalStorageSearchRepository.js';
import { localStorageTaskRepository } from '../../data/LocalStorageTaskRepository.js';
import { localStorageNoteRepository } from '../../data/LocalStorageNoteRepository.js';

export class AskWorkspaceAssistantUseCase extends UseCase {
  constructor(
    conversationRepo = localStorageConversationRepository,
    contextBuilder = new WorkspaceContextBuilder()
  ) {
    super();
    this.conversationRepo = conversationRepo;
    this.contextBuilder = contextBuilder;
    this.searchUseCase = new SearchUseCase(localStorageSearchRepository);
    this.createTaskUseCase = new CreateTaskUseCase(localStorageTaskRepository);
    this.createNoteUseCase = new CreateNoteUseCase(localStorageNoteRepository);
  }

  async execute({ userMessage, conversationId = null, spaceId = null, toolIntent = null }) {
    return this.runSafe(async () => {
      // 1. Get or create conversation thread
      let conversation = null;
      if (conversationId) {
        conversation = await this.conversationRepo.getConversationById(conversationId);
      }

      if (!conversation) {
        conversation = new ConversationEntity({
          spaceId,
          title: `Session: ${userMessage.substring(0, 30)}...`
        });
      }

      // 2. Build Workspace Context Snapshot
      const snapshot = await this.contextBuilder.buildSnapshot(spaceId);
      const systemPrompt = PromptBuilderService.buildSystemPrompt(snapshot);

      // Add user message to conversation
      conversation.addMessage({ role: 'user', content: userMessage });

      // 3. Evaluate AI Tool Contracts & Generate Response
      let aiResponseText = '';
      let toolCallsExecuted = [];

      const queryLower = userMessage.toLowerCase();

      if (toolIntent === 'weekly_review' || queryLower.includes('weekly review') || queryLower.includes('ringkasan mingguan')) {
        toolCallsExecuted.push({ name: 'weekly_review', status: 'success' });
        aiResponseText = `📊 **Weekly Activity & Workspace Review**:\n- Target Space: **${snapshot.spaceName}**\n- Completed Tasks: **${snapshot.productivity.completedTasks || 0}**\n- Active Tasks Remaining: **${snapshot.productivity.activeTasks || 0}**\n- Recent Activity Logs: **${snapshot.recentActivities.length} events logged**.\n\nEverything is aligned with Clean Architecture contracts!`;
      } else if (toolIntent === 'summarize_notes' || queryLower.includes('summarize notes') || queryLower.includes('ringkas catatan')) {
        toolCallsExecuted.push({ name: 'summarize_notes', status: 'success' });
        aiResponseText = `📝 **Notes Summary for "${snapshot.spaceName}"**:\nFound **${snapshot.notes.length} notes** in active space.\nKey topics include: Hybrid Web & Flutter Architecture, Clean Layer Boundaries, and Focus Blocks.`;
      } else if (toolIntent === 'analyze_progress' || queryLower.includes('analyze progress') || queryLower.includes('analisis progres')) {
        toolCallsExecuted.push({ name: 'analyze_progress', status: 'success' });
        aiResponseText = `📈 **Productivity Analytics Report**:\n- Completion Rate: **${snapshot.productivity.completionRate || 0}%**\n- Overdue Tasks: **${snapshot.productivity.overdueTasks || 0}**\n- Storage Usage: **${snapshot.productivity.totalFiles || 0} files** (~${snapshot.productivity.totalSizeBytes || 0} bytes).\n\n💡 *AI Recommendation*: Address overdue tasks first to increase completion velocity.`;
      } else if (toolIntent === 'create_task' || queryLower.includes('buat task') || queryLower.includes('create task')) {
        const titleMatch = userMessage.replace(/buat task|create task/gi, '').trim() || 'AI Suggested Task';
        const taskRes = await this.createTaskUseCase.execute({
          title: titleMatch,
          spaceId: snapshot.spaceId || 'spc_q4_strategy',
          priority: 'medium',
          status: 'todo'
        });

        if (taskRes.isSuccess) {
          toolCallsExecuted.push({ name: 'create_task', status: 'success', resultId: taskRes.value.id });
          aiResponseText = `✅ **Action Item Created**: "${taskRes.value.title}" has been added to your Active Space task queue!`;
        }
      } else {
        // Default Workspace Search Query
        const searchRes = await this.searchUseCase.execute({
          query: userMessage,
          spaceId: snapshot.spaceId
        });

        if (searchRes.isSuccess && searchRes.value.length > 0) {
          toolCallsExecuted.push({ name: 'search_workspace', status: 'success', matchesCount: searchRes.value.length });
          aiResponseText = `🔍 **Workspace Search Results**:\nFound **${searchRes.value.length} items** matching "${userMessage}":\n` +
            searchRes.value.map((m) => `- [${m.type.toUpperCase()}] **${m.title}** (${m.snippet})`).join('\n');
        } else {
          aiResponseText = `🤖 Based on your active workspace context in **"${snapshot.spaceName}"**:\nYou currently have **${snapshot.productivity.activeTasks || 0} active tasks** and **${snapshot.notes.length} notes**. How can I assist you further with this space?`;
        }
      }

      // Add assistant message with tool calls executed
      const assistantMsg = conversation.addMessage({
        role: 'assistant',
        content: aiResponseText,
        toolCalls: toolCallsExecuted
      });

      // Save conversation thread
      await this.conversationRepo.saveConversation(conversation);

      return {
        conversation,
        assistantMsg
      };
    });
  }
}
