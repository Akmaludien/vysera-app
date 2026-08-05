import '../models/memory_entry.dart';
import '../stores/memory_store.dart';

class UpdateMemoryUseCase {
  final MemoryStore store;

  UpdateMemoryUseCase(this.store);

  Future<void> execute(MemoryEntry memory) => store.update(memory);
}
