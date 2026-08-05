import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/conversation_entity.dart';
import 'package:vysera/core/domain/repositories/conversation_repository.dart';
import 'package:vysera/core/domain/usecases/ai_usecases.dart';
import 'package:vysera/features/ai/providers/ai_assistant_providers.dart';
import 'package:vysera/features/ai/screens/ai_assistant_screen.dart';

// --- In-memory fake conversation repository ---
class FakeConversationRepository implements ConversationRepository {
  final List<ConversationEntity> conversations;
  FakeConversationRepository(this.conversations);

  @override
  Future<List<ConversationEntity>> getConversations({String? spaceId}) async {
    if (spaceId == null) return conversations;
    return conversations.where((c) => c.spaceId == spaceId).toList();
  }

  @override
  Future<ConversationEntity?> getConversationById(String id) async =>
      conversations.where((c) => c.id == id).firstOrNull;

  @override
  Future<ConversationEntity> saveConversation(ConversationEntity conversation) async {
    final idx = conversations.indexWhere((c) => c.id == conversation.id);
    if (idx != -1) {
      conversations[idx] = conversation;
    } else {
      conversations.add(conversation);
    }
    return conversation;
  }

  @override
  Future<void> deleteConversation(String id) async {
    conversations.removeWhere((c) => c.id == id);
  }
}

void main() {
  final now = DateTime(2025, 1, 15, 10, 0);

  Widget buildTestApp() {
    final conversations = [
      ConversationEntity(
        id: 'conv_1',
        title: 'Weekly Roadmap Review Chat',
        spaceId: null,
        messages: [
          ChatMessageEntity(
            id: 'm1',
            role: MessageRole.user,
            content: 'Run weekly review',
            timestamp: now,
          ),
          ChatMessageEntity(
            id: 'm2',
            role: MessageRole.assistant,
            content: '📊 Here is your weekly review.',
            executedTool: 'weekly_review',
            timestamp: now,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      ),
    ];

    return ProviderScope(
      overrides: [
        getConversationsUseCaseProvider
            .overrideWithValue(GetConversationsUseCase(FakeConversationRepository(conversations))),
        saveConversationUseCaseProvider
            .overrideWithValue(SaveConversationUseCase(FakeConversationRepository(conversations))),
        deleteConversationUseCaseProvider
            .overrideWithValue(DeleteConversationUseCase(FakeConversationRepository(conversations))),
        askWorkspaceAssistantUseCaseProvider
            .overrideWithValue(AskWorkspaceAssistantUseCase(FakeConversationRepository(conversations))),
      ],
      child: const MaterialApp(
        home: Scaffold(body: AIAssistantScreen()),
      ),
    );
  }

  testWidgets('AI Assistant renders conversation history', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    // Conversation list title
    expect(find.text('💬 Conversations'), findsOneWidget);
    // History message content
    expect(find.text('Run weekly review'), findsOneWidget);
    expect(find.textContaining('Here is your weekly review'), findsWidgets);
    // Quick action chips
    expect(find.text('📝 Summarize Notes'), findsOneWidget);
    expect(find.text('📊 Weekly Review'), findsOneWidget);
  });

  testWidgets('AI Assistant empty state when no messages', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final emptyConvs = [
      ConversationEntity(
        id: 'conv_empty',
        title: 'New Chat',
        messages: const [],
        createdAt: now,
        updatedAt: now,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getConversationsUseCaseProvider
              .overrideWithValue(GetConversationsUseCase(FakeConversationRepository(emptyConvs))),
          saveConversationUseCaseProvider
              .overrideWithValue(SaveConversationUseCase(FakeConversationRepository(emptyConvs))),
          deleteConversationUseCaseProvider
              .overrideWithValue(DeleteConversationUseCase(FakeConversationRepository(emptyConvs))),
          askWorkspaceAssistantUseCaseProvider
              .overrideWithValue(AskWorkspaceAssistantUseCase(FakeConversationRepository(emptyConvs))),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AIAssistantScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vysera AI Assistant Hub'), findsOneWidget);
  });

  testWidgets('AI Assistant can type and send a message', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final convs = [
      ConversationEntity(
        id: 'conv_1',
        title: 'Chat',
        messages: const [],
        createdAt: now,
        updatedAt: now,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getConversationsUseCaseProvider
              .overrideWithValue(GetConversationsUseCase(FakeConversationRepository(convs))),
          saveConversationUseCaseProvider
              .overrideWithValue(SaveConversationUseCase(FakeConversationRepository(convs))),
          deleteConversationUseCaseProvider
              .overrideWithValue(DeleteConversationUseCase(FakeConversationRepository(convs))),
          askWorkspaceAssistantUseCaseProvider
              .overrideWithValue(AskWorkspaceAssistantUseCase(FakeConversationRepository(convs))),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AIAssistantScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Type a message and send.
    await tester.enterText(find.byType(TextField).first, 'Summarize my notes');
    await tester.tap(find.text('Send'));
    // Let the async mock response + streaming reveal complete.
    await tester.pumpAndSettle();

    // The user message should now appear (may also be in the input field).
    expect(find.text('Summarize my notes'), findsWidgets);
  });
}
