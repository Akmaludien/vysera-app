import '../stores/memory_store.dart';

class DeleteMemoryUseCase {
  final MemoryStore store;

  DeleteMemoryUseCase(this.store);

  Future<void> execute(String id) => store.delete(id);
}
