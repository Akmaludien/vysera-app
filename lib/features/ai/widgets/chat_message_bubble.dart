import 'package:flutter/material.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/conversation_entity.dart';
import '../engine/ai_workspace_assistant_engine.dart';

/// A single chat message bubble (user / assistant), with optional executed
/// tool badge and streaming text support.
class ChatMessageBubble extends StatelessWidget {
  final ChatMessageEntity message;
  final bool isStreaming;
  final String? streamingText;

  const ChatMessageBubble({
    super.key,
    required this.message,
    this.isStreaming = false,
    this.streamingText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.role == MessageRole.user;

    final displayText = isStreaming && streamingText != null
        ? streamingText!
        : message.content;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!isUser) ...[
          const VyseraAvatar(name: 'AI', radius: 16.0),
          const SizedBox(width: 8.0),
        ],
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 520.0),
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: isUser
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.executedTool != null || (isStreaming && message.executedTool != null)) ...[
                  VyseraBadge(
                    label: 'TOOL: ${(message.executedTool ?? '').toUpperCase()}',
                    variant: VyseraBadgeVariant.warning,
                  ),
                  const SizedBox(height: 8.0),
                ],
                Text(
                  displayText,
                  style: theme.textTheme.bodyMedium,
                ),
                if (isStreaming) ...[
                  const SizedBox(height: 6.0),
                  Row(
                    children: [
                      const SizedBox(
                        width: 10.0,
                        height: 10.0,
                        child: CircularProgressIndicator(strokeWidth: 2.0),
                      ),
                      const SizedBox(width: 6.0),
                      Text(
                        'Streaming...',
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (isUser) ...[
          const SizedBox(width: 8.0),
          const VyseraAvatar(name: 'Me', radius: 16.0),
        ],
      ],
    );
  }
}

/// Quick action chip row (Summarize Notes, Weekly Review, Analyze Progress,
/// Create Task) — Web MVP parity.
class QuickActionChips extends StatelessWidget {
  final ValueChanged<String> onSelected;

  const QuickActionChips({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final action in AIQuickAction.all) ...[
            VyseraChip(
              label: AIQuickAction.label(action),
              onTap: () => onSelected(action),
            ),
            const SizedBox(width: 8.0),
          ],
        ],
      ),
    );
  }
}

/// Prompt history chips — re-run a previously sent prompt.
class PromptHistoryChips extends StatelessWidget {
  final List<PromptHistoryEntry> history;
  final ValueChanged<String> onSelected;
  final VoidCallback? onClear;

  const PromptHistoryChips({
    super.key,
    required this.history,
    required this.onSelected,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();
    final recent = history.length > 8 ? history.sublist(history.length - 8) : history;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('🕘 Prompt History', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
            if (onClear != null)
              VyseraIconButton(
                icon: Icons.clear_all,
                size: 16.0,
                tooltip: 'Clear history',
                onPressed: onClear,
              ),
          ],
        ),
        const SizedBox(height: 6.0),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final entry in recent) ...[
                ActionChip(
                  label: Text(
                    entry.prompt.length > 24 ? '${entry.prompt.substring(0, 24)}…' : entry.prompt,
                    style: const TextStyle(fontSize: 12.0),
                  ),
                  onPressed: () => onSelected(entry.prompt),
                ),
                const SizedBox(width: 6.0),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
