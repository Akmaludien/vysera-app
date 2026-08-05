import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/today/providers/today_dashboard_providers.dart';
import '../stores/memory_store.dart';
import '../rankers/memory_ranker.dart';
import '../retrievers/memory_retriever.dart';
import '../summarizers/conversation_summarizer.dart';
import '../services/workspace_snapshot_service.dart';
import '../usecases/save_memory_usecase.dart';
import '../usecases/retrieve_memory_usecase.dart';
import '../usecases/update_memory_usecase.dart';
import '../usecases/delete_memory_usecase.dart';
import '../usecases/summarize_conversation_usecase.dart';
import '../usecases/create_workspace_snapshot_usecase.dart';

// --- Memory Store Provider ---
final memoryStoreProvider = Provider<MemoryStore>((ref) {
  return HermesMemoryStore();
});

// --- Memory Ranker Provider ---
final memoryRankerProvider = Provider<MemoryRanker>((ref) {
  return MemoryRanker();
});

// --- Memory Retriever Provider ---
final memoryRetrieverProvider = Provider<MemoryRetriever>((ref) {
  return MemoryRetriever(
    store: ref.watch(memoryStoreProvider),
    ranker: ref.watch(memoryRankerProvider),
  );
});

// --- Conversation Summarizer Provider ---
final conversationSummarizerProvider = Provider<ConversationSummarizer>((ref) {
  return ConversationSummarizer(
    memoryStore: ref.watch(memoryStoreProvider),
  );
});

// --- Workspace Snapshot Service Provider ---
final workspaceSnapshotServiceProvider = Provider<WorkspaceSnapshotService>((ref) {
  return WorkspaceSnapshotService(
    memoryStore: ref.watch(memoryStoreProvider),
    spaceRepo: ref.watch(spaceRepoProvider),
    taskRepo: ref.watch(taskRepoProvider),
    noteRepo: ref.watch(noteRepoProvider),
    fileRepo: ref.watch(fileRepoProvider),
    calendarRepo: ref.watch(calendarRepoProvider),
    activityRepo: ref.watch(activityRepoProvider),
    profileRepo: ref.watch(profileRepoProvider),
    settingsRepo: ref.watch(settingsRepoProvider),
  );
});

// --- UseCase Providers ---
final saveMemoryUseCaseProvider = Provider<SaveMemoryUseCase>((ref) {
  return SaveMemoryUseCase(ref.watch(memoryStoreProvider));
});

final retrieveMemoryUseCaseProvider = Provider<RetrieveMemoryUseCase>((ref) {
  return RetrieveMemoryUseCase(ref.watch(memoryRetrieverProvider));
});

final updateMemoryUseCaseProvider = Provider<UpdateMemoryUseCase>((ref) {
  return UpdateMemoryUseCase(ref.watch(memoryStoreProvider));
});

final deleteMemoryUseCaseProvider = Provider<DeleteMemoryUseCase>((ref) {
  return DeleteMemoryUseCase(ref.watch(memoryStoreProvider));
});

final summarizeConversationUseCaseProvider = Provider<SummarizeConversationUseCase>((ref) {
  return SummarizeConversationUseCase(ref.watch(conversationSummarizerProvider));
});

final createWorkspaceSnapshotUseCaseProvider = Provider<CreateWorkspaceSnapshotUseCase>((ref) {
  return CreateWorkspaceSnapshotUseCase(ref.watch(workspaceSnapshotServiceProvider));
});
