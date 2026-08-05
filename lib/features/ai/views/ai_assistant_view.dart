import 'package:flutter/material.dart';
import '../../../core/contracts/ai_provider_adapter_contract.dart';
import '../../../core/services/ai/ai_service_factory.dart';

class AIAssistantView extends StatefulWidget {
  const AIAssistantView({super.key});

  @override
  State<AIAssistantView> createState() => _AIAssistantViewState();
}

class _AIAssistantViewState extends State<AIAssistantView> {
  final AIServiceFactory _aiFactory = AIServiceFactory();
  final List<AIMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();

  AIProviderType _selectedProvider = AIProviderType.openai;
  bool _isLoading = false;
  int _totalTokensUsed = 0;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.smart_toy_rounded, size: 24),
            const SizedBox(width: 10),
            const Text('AI Assistant'),
            const Spacer(),
            // Provider Selector Dropdown
            DropdownButton<AIProviderType>(
              value: _selectedProvider,
              underline: const SizedBox(),
              onChanged: (type) {
                if (type != null) {
                  setState(() {
                    _selectedProvider = type;
                  });
                }
              },
              items: AIProviderType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(
                    _aiFactory.getAdapter(type).providerName,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Token Counter Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            child: Row(
              children: [
                Icon(
                  Icons.generating_tokens_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tokens Used: $_totalTokensUsed',
                  style: theme.textTheme.labelMedium,
                ),
                const Spacer(),
                Text(
                  'BYO Key Mode • 100% Private',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Messages Stream List
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Ask AI Assistant anything...',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg.role == 'user';
                      return Align(
                        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          decoration: BoxDecoration(
                            color: isUser
                                ? theme.colorScheme.primary
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            msg.content,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isUser
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),

          // Input Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: const InputDecoration(
                      hintText: 'Type your message...',
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded),
                  color: theme.colorScheme.primary,
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isLoading) return;

    final userMsg = AIMessage(role: 'user', content: text);
    setState(() {
      _messages.add(userMsg);
      _inputController.clear();
      _isLoading = true;
    });

    try {
      final adapter = _aiFactory.getAdapter(_selectedProvider);
      final response = await adapter.generateResponse(
        messages: _messages,
        apiKey: 'byo_key_placeholder',
      );

      setState(() {
        _messages.add(AIMessage(role: 'assistant', content: response.content));
        _totalTokensUsed += response.tokenUsage;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(AIMessage(role: 'assistant', content: 'Error: ${e.toString()}'));
        _isLoading = false;
      });
    }
  }
}
