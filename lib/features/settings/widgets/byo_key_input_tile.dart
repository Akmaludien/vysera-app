import 'package:flutter/material.dart';
import '../../../core/contracts/ai_provider_adapter_contract.dart';

class BYOKeyInputTile extends StatefulWidget {
  final AIProviderType providerType;
  final String initialKey;
  final ValueChanged<String>? onKeySaved;

  const BYOKeyInputTile({
    super.key,
    required this.providerType,
    this.initialKey = '',
    this.onKeySaved,
  });

  @override
  State<BYOKeyInputTile> createState() => _BYOKeyInputTileState();
}

class _BYOKeyInputTileState extends State<BYOKeyInputTile> {
  late TextEditingController _keyController;
  bool _isObscured = true;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.initialKey);
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final providerName = _getProviderTitle(widget.providerType);
    final hasKey = _keyController.text.isNotEmpty;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getProviderIcon(widget.providerType),
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  providerName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: hasKey || widget.providerType == AIProviderType.ollama
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.providerType == AIProviderType.ollama
                        ? 'OFFLINE / LOCAL'
                        : (hasKey ? 'KEY CONFIGURED' : 'NO KEY SET'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: hasKey || widget.providerType == AIProviderType.ollama
                          ? Colors.green
                          : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.providerType != AIProviderType.ollama) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _keyController,
                obscureText: _isObscured,
                decoration: InputDecoration(
                  hintText: 'Enter $providerName API Key (e.g. sk-...)',
                  isDense: true,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          _isObscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          size: 18,
                        ),
                        onPressed: () {
                          setState(() {
                            _isObscured = !_isObscured;
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.check_rounded, size: 18),
                        color: theme.colorScheme.primary,
                        onPressed: () {
                          if (widget.onKeySaved != null) {
                            widget.onKeySaved!(_keyController.text);
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$providerName API Key saved locally'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getProviderTitle(AIProviderType type) {
    switch (type) {
      case AIProviderType.openai:
        return 'OpenAI API Key';
      case AIProviderType.anthropic:
        return 'Anthropic Claude Key';
      case AIProviderType.gemini:
        return 'Google Gemini Key';
      case AIProviderType.ollama:
        return 'Ollama Local LLM';
    }
  }

  IconData _getProviderIcon(AIProviderType type) {
    switch (type) {
      case AIProviderType.openai:
        return Icons.auto_awesome_rounded;
      case AIProviderType.anthropic:
        return Icons.psychology_rounded;
      case AIProviderType.gemini:
        return Icons.stars_rounded;
      case AIProviderType.ollama:
        return Icons.computer_rounded;
    }
  }
}
