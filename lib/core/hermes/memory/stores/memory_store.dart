import '../models/memory_entry.dart';
import '../models/memory_type.dart';

abstract class MemoryStore {
  Future<void> save(MemoryEntry memory);
  Future<void> update(MemoryEntry memory);
  Future<void> delete(String id);
  Future<MemoryEntry?> getById(String id);
  Future<List<MemoryEntry>> search({String? query, MemoryType? type, String? tag, int limit = 20});
  Future<List<MemoryEntry>> recent({int limit = 10, MemoryType? type});
  Future<List<MemoryEntry>> important({double threshold = 0.7, int limit = 10});
  Future<void> clear();
}

class HermesMemoryStore implements MemoryStore {
  final Map<String, MemoryEntry> _store = {};

  @override
  Future<void> save(MemoryEntry memory) async {
    _store[memory.id] = memory;
  }

  @override
  Future<void> update(MemoryEntry memory) async {
    _store[memory.id] = memory;
  }

  @override
  Future<void> delete(String id) async {
    _store.remove(id);
  }

  @override
  Future<MemoryEntry?> getById(String id) async {
    final entry = _store[id];
    if (entry != null) {
      final updated = entry.copyWith(
        accessCount: entry.accessCount + 1,
        lastAccessed: DateTime.now(),
      );
      _store[id] = updated;
      return updated;
    }
    return null;
  }

  @override
  Future<List<MemoryEntry>> search({
    String? query,
    MemoryType? type,
    String? tag,
    int limit = 20,
  }) async {
    var entries = _store.values.toList();

    if (type != null) {
      entries = entries.where((e) => e.type == type).toList();
    }

    if (tag != null && tag.isNotEmpty) {
      entries = entries.where((e) => e.tags.contains(tag)).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      entries = entries.where((e) {
        final inTitle = e.title.toLowerCase().contains(q);
        final inContent = e.content.toLowerCase().contains(q);
        final inSummary = e.summary?.toLowerCase().contains(q) ?? false;
        final inTags = e.tags.any((t) => t.toLowerCase().contains(q));
        return inTitle || inContent || inSummary || inTags;
      }).toList();
    }

    entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entries.take(limit).toList();
  }

  @override
  Future<List<MemoryEntry>> recent({int limit = 10, MemoryType? type}) async {
    var entries = _store.values.toList();
    if (type != null) {
      entries = entries.where((e) => e.type == type).toList();
    }
    entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entries.take(limit).toList();
  }

  @override
  Future<List<MemoryEntry>> important({double threshold = 0.7, int limit = 10}) async {
    var entries = _store.values.where((e) => e.importanceScore >= threshold).toList();
    entries.sort((a, b) => b.importanceScore.compareTo(a.importanceScore));
    return entries.take(limit).toList();
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}
