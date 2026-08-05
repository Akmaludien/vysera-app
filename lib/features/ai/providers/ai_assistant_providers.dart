import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/conversation_entity.dart';
import '../../../core/domain/usecases/ai_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../../core/hermes/models/hermes_context.dart';
import '../../../core/hermes/plugins/providers/plugin_providers.dart';
import '../../../core/hermes/providers/hermes_core_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';
import '../engine/ai_workspace_assistant_engine.dart';

// --- Use Case Providers (reused from core domain) ---
final getConversationsUseCaseProvider = Provider((ref) => GetConversationsUseCase(ref.watch(conversationRepoProvider)));
final saveConversationUseCaseProvider = Provider((ref) => SaveConversationUseCase(ref.watch(conversationRepoProvider)));
final deleteConversationUseCaseProvider = Provider((ref) => DeleteConversationUseCase(ref.watch(conversationRepoProvider)));
final askWorkspaceAssistantUseCaseProvider = Provider((ref) => AskWorkspaceAssistantUseCase(ref.watch(conversationRepoProvider)));

/// Streaming abstraction: a chunk of the assistant's response being streamed.
///
/// Phase 21 does NOT connect an external AI provider (BYO API comes later in
/// AI Runtime Integration). The "stream" is a deterministic, chunked emission
/// of the `AskWorkspaceAssistantUseCase` response so the UI has a real
/// streaming contract to render (progressive token/character reveal).
class AIStreamChunk {
  final String text;
  final bool isDone;
  final String? toolExecuted;

  const AIStreamChunk({required this.text, this.isDone = false, this.toolExecuted});
}

/// AI Assistant State.
class AiAssistantState {
  final List<ConversationEntity> conversations;
  final ConversationEntity? activeConversation;
  final bool isTyping;
  final bool isLoading;
  final bool isStreaming;
  final String streamingText;
  final String? executedTool;
  final List<PromptHistoryEntry> promptHistory;
  final HermesContext? workspaceContext;
  final String? error;

  const AiAssistantState({
    this.conversations = const [],
    this.activeConversation,
    this.isTyping = false,
    this.isLoading = false,
    this.isStreaming = false,
    this.streamingText = '',
    this.executedTool,
    this.promptHistory = const [],
    this.workspaceContext,
    this.error,
  });

  AiAssistantState copyWith({
    List<ConversationEntity>? conversations,
    ConversationEntity? activeConversation,
    bool clearActive = false,
    bool? isTyping,
    bool? isLoading,
    bool? isStreaming,
    String? streamingText,
    bool clearStreaming = false,
    String? executedTool,
    bool clearExecutedTool = false,
    List<PromptHistoryEntry>? promptHistory,
    HermesContext? workspaceContext,
    bool clearWorkspaceContext = false,
    String? error,
  }) {
    return AiAssistantState(
      conversations: conversations ?? this.conversations,
      activeConversation: clearActive ? null : (activeConversation ?? this.activeConversation),
      isTyping: isTyping ?? this.isTyping,
      isLoading: isLoading ?? this.isLoading,
      isStreaming: isStreaming ?? this.isStreaming,
      streamingText: clearStreaming ? '' : (streamingText ?? this.streamingText),
      executedTool: clearExecutedTool ? null : (executedTool ?? this.executedTool),
      promptHistory: promptHistory ?? this.promptHistory,
      workspaceContext: clearWorkspaceContext ? null : (workspaceContext ?? this.workspaceContext),
      error: error,
    );
  }

  /// Whether the UI should show the streaming placeholder.
  bool get showStreaming => isStreaming && streamingText.isNotEmpty;
}

class AiAssistantNotifier extends StateNotifier<AiAssistantState> {
  final Ref ref;
  Timer? _streamTimer;
  final List<String> _streamChunks = [];

  AiAssistantNotifier(this.ref) : super(const AiAssistantState()) {
    loadConversations();
  }

  Future<void> loadConversations() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final useCase = ref.read(getConversationsUseCaseProvider);

    final res = await useCase.execute(spaceId: activeSpace?.id);

    if (res.isSuccess) {
      final list = res.valueOrNull ?? [];
      state = state.copyWith(
        conversations: list,
        activeConversation: list.isNotEmpty ? list.first : null,
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
    await _loadWorkspaceContext();
  }

  /// Builds the workspace context (Active Space, tasks, notes, files,
  /// calendar, activity, productivity) via the Workspace Context Builder.
  Future<void> _loadWorkspaceContext() async {
    try {
      final builder = ref.read(workspaceContextBuilderProvider);
      final activeSpace = ref.read(activeSpaceProvider);
      final context = await builder.buildContext(activeSpace: activeSpace);
      state = state.copyWith(workspaceContext: context);
    } catch (_) {
      // Context injection is best-effort; never block the chat on it.
    }
  }

  void selectConversation(ConversationEntity conv) {
    state = state.copyWith(activeConversation: conv, clearStreaming: true, clearExecutedTool: true);
  }

  Future<void> createNewConversation() async {
    final activeSpace = ref.read(activeSpaceProvider);
    final newConv = ConversationEntity(
      id: 'conv_${DateTime.now().millisecondsSinceEpoch}',
      title: 'New Workspace Chat',
      spaceId: activeSpace?.id,
      messages: const [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final useCase = ref.read(saveConversationUseCaseProvider);
    await useCase.execute(newConv);
    await loadConversations();
  }

  void clearPromptHistory() {
    state = state.copyWith(promptHistory: const []);
  }

  Future<void> sendMessage(String text, [String? toolAction]) async {
    if (text.trim().isEmpty && toolAction == null) return;
    final activeConv = state.activeConversation;
    if (activeConv == null) return;

    final prompt = text.trim().isEmpty ? toolAction! : text.trim();

    // Add to prompt history (dedup consecutive identical prompts).
    final history = List<PromptHistoryEntry>.from(state.promptHistory);
    if (history.isEmpty || history.last.prompt != prompt) {
      history.add(PromptHistoryEntry(prompt: prompt, timestamp: DateTime.now()));
      if (history.length > 20) history.removeAt(0);
    }
    state = state.copyWith(promptHistory: history);

    final userMsg = ChatMessageEntity(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      role: MessageRole.user,
      content: prompt,
      timestamp: DateTime.now(),
    );

    final updatedMessages = List<ChatMessageEntity>.from(activeConv.messages)..add(userMsg);
    final updatedConv = activeConv.copyWith(messages: updatedMessages);

    state = state.copyWith(activeConversation: updatedConv, isTyping: true, clearStreaming: true, clearExecutedTool: true);

    final activeSpace = ref.read(activeSpaceProvider);

    // Resolve quick-action tool for the Plugin Runtime placeholder.
    final toolName = AIWorkspaceAssistantEngine.quickActionToTool(toolAction ?? prompt);

    // Workspace Context Injection: enrich prompt with live workspace context.
    final enrichedPrompt = AIWorkspaceAssistantEngine.buildContextAwarePrompt(prompt, state.workspaceContext);

    // Tool execution placeholder via Plugin Runtime (permission-checked).
    String? toolResult;
    if (toolName != null) {
      final executor = ref.read(pluginExecutorProvider);
      final res = await executor.execute(toolName, {'query': prompt, 'title': prompt});
      toolResult = res.success ? '${res.data}' : 'Tool unavailable: ${res.error}';
    }

    final askUseCase = ref.read(askWorkspaceAssistantUseCaseProvider);
    final res = await askUseCase.execute(
      userPrompt: enrichedPrompt,
      spaceName: activeSpace?.name,
      taskCount: state.workspaceContext?.activeTasks.length ?? 3,
      notesCount: state.workspaceContext?.recentNotes.length ?? 2,
      filesCount: state.workspaceContext?.recentFiles.length ?? 3,
      actionTool: toolAction ?? prompt,
    );

    if (res.isSuccess && res.valueOrNull != null) {
      final assistantMsg = res.valueOrNull!;
      // If a plugin tool actually ran, surface its id as the executed tool.
      final effectiveTool = toolName ?? assistantMsg.executedTool;
      final finalMsg = ChatMessageEntity(
        id: assistantMsg.id,
        role: assistantMsg.role,
        content: toolResult != null && assistantMsg.content.contains('Action Initiated')
            ? '${assistantMsg.content}\n\n🛠️ Plugin Runtime: $toolResult'
            : assistantMsg.content,
        executedTool: effectiveTool,
        timestamp: assistantMsg.timestamp,
      );
      final finalMessages = List<ChatMessageEntity>.from(updatedConv.messages)..add(finalMsg);
      final finalConv = updatedConv.copyWith(messages: finalMessages);

      state = state.copyWith(
        activeConversation: finalConv,
        isTyping: false,
        clearStreaming: true,
        executedTool: effectiveTool,
      );

      final saveUseCase = ref.read(saveConversationUseCaseProvider);
      await saveUseCase.execute(finalConv);

      // Emit a deterministic streaming reveal of the final message text.
      _startStreamReveal(finalMsg.content, effectiveTool);
    } else {
      state = state.copyWith(isTyping: false, error: res.errorOrNull.toString());
    }
  }

  /// Streaming-response abstraction: reveals the assistant text in chunks so
  /// the UI can render progressive streaming (no external provider needed).
  void _startStreamReveal(String fullText, String? tool) {
    _streamTimer?.cancel();
    _streamChunks.clear();
    final chars = fullText.split('');
    const chunkSize = 20;
    for (var i = 0; i < chars.length; i += chunkSize) {
      final end = (i + chunkSize < chars.length) ? i + chunkSize : chars.length;
      _streamChunks.add(chars.sublist(i, end).join());
    }

    state = state.copyWith(isStreaming: true, streamingText: '', executedTool: tool);
    var index = 0;

    void pumpNextChunk() {
      if (index >= _streamChunks.length) {
        _streamTimer = null;
        state = state.copyWith(isStreaming: false, clearStreaming: true);
        return;
      }
      state = state.copyWith(
        isStreaming: true,
        streamingText: state.streamingText + _streamChunks[index],
      );
      index++;
      // Chain one-shot timers so no periodic timer stays pending after the
      // reveal completes (also keeps widget tests deterministic).
      _streamTimer = Timer(const Duration(milliseconds: 16), pumpNextChunk);
    }

    _streamTimer = Timer(const Duration(milliseconds: 16), pumpNextChunk);
  }

  Future<void> executeQuickAction(String actionLabel) async {
    await sendMessage(actionLabel, actionLabel);
  }

  /// Re-runs a prompt from the prompt history.
  Future<void> runPromptFromHistory(String prompt) async {
    await sendMessage(prompt);
  }

  Future<void> deleteConversation(String id) async {
    final useCase = ref.read(deleteConversationUseCaseProvider);
    final res = await useCase.execute(id);
    if (res.isSuccess) {
      await loadConversations();
    }
  }

  Future<void> refresh() async {
    await loadConversations();
  }

  @override
  void dispose() {
    _streamTimer?.cancel();
    super.dispose();
  }
}

/// Primary AI Assistant provider.
final aiAssistantNotifierProvider = StateNotifierProvider<AiAssistantNotifier, AiAssistantState>((ref) {
  return AiAssistantNotifier(ref);
});

/// Backward-compatible alias: the old `aiNotifierProvider` name still works.
final aiNotifierProvider = aiAssistantNotifierProvider;
