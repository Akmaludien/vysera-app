import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/conversation_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/ai_assistant_providers.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/workspace_context_panel.dart';

/// AI Assistant Hub — full chat interface with conversation history,
/// streaming-response abstraction, Workspace Context Injection, Active Space
/// awareness, tool execution placeholder via Plugin Runtime, conversation
/// management, prompt history, quick actions, loading/error/empty states,
/// toast feedback, and responsive Desktop/Tablet/Mobile layouts.
class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendCurrentMessage([String? toolAction]) {
    final text = _inputController.text.trim();
    if (text.isEmpty && toolAction == null) return;
    ref.read(aiAssistantNotifierProvider.notifier).sendMessage(
          text.isEmpty ? toolAction! : text,
          toolAction,
        );
    _inputController.clear();
    _scrollToBottom();
  }

  void _runQuickAction(String action) {
    _sendCurrentMessage(action);
  }

  void _runPromptHistory(String prompt) {
    _sendCurrentMessage(prompt);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiAssistantNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final notifier = ref.read(aiAssistantNotifierProvider.notifier);
    final isDesktop = Breakpoints.isDesktop(context);
    final isTablet = Breakpoints.isTablet(context);

    // Active Space Listener
    ref.listen(activeSpaceProvider, (prev, next) {
      notifier.loadConversations();
    });

    if (state.isLoading && state.conversations.isEmpty) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 300.0),
      );
    }

    if (state.error != null && state.conversations.isEmpty) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => notifier.loadConversations(),
        ),
      );
    }

    final activeConv = state.activeConversation;

    // --- CONVERSATION LIST PANEL ---
    Widget conversationListPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('💬 Conversations', style: Theme.of(context).textTheme.titleMedium),
            VyseraIconButton(
              icon: Icons.add_comment_outlined,
              tooltip: 'New Chat',
              onPressed: () => notifier.createNewConversation(),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.conversations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8.0),
          itemBuilder: (context, index) {
            final conv = state.conversations[index];
            final isSelected = activeConv?.id == conv.id;

            return VyseraCard(
              isBento: false,
              onTap: () => notifier.selectConversation(conv),
              child: Row(
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 18.0,
                    color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      conv.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Theme.of(context).colorScheme.primary : null,
                      ),
                    ),
                  ),
                  VyseraIconButton(
                    icon: Icons.close,
                    size: 16.0,
                    onPressed: () {
                      VyseraDeleteDialog.show(
                        context,
                        itemName: conv.title,
                        onDelete: () => notifier.deleteConversation(conv.id),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );

    // --- CHAT INTERFACE PANEL ---
    Widget chatInterfacePanel = Column(
      children: [
        // Quick Actions
        QuickActionChips(onSelected: _runQuickAction),
        const SizedBox(height: 12.0),

        // Prompt History (if any)
        PromptHistoryChips(
          history: state.promptHistory,
          onSelected: _runPromptHistory,
          onClear: () => notifier.clearPromptHistory(),
        ),
        if (state.promptHistory.isNotEmpty) const SizedBox(height: 12.0),

        // Scrollable Messages List
        Expanded(
          child: activeConv == null || (activeConv.messages.isEmpty && !state.isStreaming)
              ? SingleChildScrollView(
                  child: SizedBox(
                    height: 260.0,
                    child: VyseraEmptyState(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Vysera AI Assistant Hub',
                      description: 'Ask anything about your active space, tasks, notes, files, or calendar.',
                    ),
                  ),
                )
              : ListView.separated(
                  controller: _scrollController,
                  itemCount: activeConv.messages.length + (state.isStreaming ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                  itemBuilder: (context, index) {
                    if (index == activeConv.messages.length && state.isStreaming) {
                      // Streaming placeholder bubble for the in-progress message.
                      return ChatMessageBubble(
                        message: ChatMessageEntity(
                          id: 'streaming',
                          role: MessageRole.assistant,
                          content: state.streamingText.isEmpty ? '…' : state.streamingText,
                          executedTool: state.executedTool,
                          timestamp: DateTime.now(),
                        ),
                        isStreaming: true,
                        streamingText: state.streamingText,
                      );
                    }

                    final msg = activeConv.messages[index];
                    // If the last assistant message is still being streamed,
                    // show it with streaming text instead of the full text.
                    final isLastStreaming = state.isStreaming &&
                        index == activeConv.messages.length - 1 &&
                        msg.role == MessageRole.assistant &&
                        msg.content == state.streamingText;

                    return ChatMessageBubble(
                      message: msg,
                      isStreaming: isLastStreaming,
                      streamingText: isLastStreaming ? state.streamingText : null,
                    );
                  },
                ),
        ),
        const SizedBox(height: 12.0),

        // Message Input Row
        Row(
          children: [
            Expanded(
              child: VyseraTextField(
                label: '',
                placeholder: 'Ask AI assistant about your workspace...',
                controller: _inputController,
              ),
            ),
            const SizedBox(width: 8.0),
            VyseraButton(
              label: 'Send',
              icon: Icons.send,
              onPressed: state.isStreaming ? null : () => _sendCurrentMessage(),
            ),
          ],
        ),
      ],
    );

    // --- RESPONSIVE DESKTOP (3 PANELS) ---
    if (isDesktop) {
      return AdaptivePadding(
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 140.0,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Conversations
              Expanded(
                flex: 3,
                child: SingleChildScrollView(child: conversationListPanel),
              ),
              const SizedBox(width: 20.0),
              // Middle: Chat
              Expanded(
                flex: 6,
                child: chatInterfacePanel,
              ),
              const SizedBox(width: 20.0),
              // Right: Workspace Context
              Expanded(
                flex: 3,
                child: SingleChildScrollView(
                  child: WorkspaceContextPanel(context: state.workspaceContext),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // --- RESPONSIVE TABLET (2 PANELS) ---
    if (isTablet) {
      return AdaptivePadding(
        child: SizedBox(
          height: MediaQuery.of(context).size.height - 140.0,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: SingleChildScrollView(child: conversationListPanel),
              ),
              const SizedBox(width: 20.0),
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    WorkspaceContextPanel(context: state.workspaceContext),
                    const SizedBox(height: 12.0),
                    Expanded(child: chatInterfacePanel),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // --- MOBILE (SINGLE COLUMN) ---
    return AdaptivePadding(
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 140.0,
        child: Column(
          children: [
            if (activeSpace != null)
              WorkspaceContextPanel(context: state.workspaceContext),
            if (activeSpace != null) const SizedBox(height: 12.0),
            Expanded(child: chatInterfacePanel),
          ],
        ),
      ),
    );
  }
}
