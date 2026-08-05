/// Backward-compatible barrel for the AI Assistant providers.
///
/// Phase 21 moved the AI Assistant state/notifier into
/// `ai_assistant_providers.dart` (AiAssistantNotifier / AiAssistantState).
/// This file re-exports everything so existing imports of
/// `ai_providers.dart` keep compiling unchanged.
library;

export 'ai_assistant_providers.dart';
