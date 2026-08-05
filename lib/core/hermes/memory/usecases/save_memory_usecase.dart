import '../models/memory_entry.dart';
import '../stores/memory_store.dart';

class SaveMemoryUseCase {
  final MemoryStore store;

  SaveMemoryUseCase(this.store);

  Future<void> execute(MemoryEntry memory) => store.save(memory);
}
