import '../../domain/entities/space_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/file_entity.dart';
import '../../domain/entities/calendar_event_entity.dart';

enum SearchCategory { all, spaces, notes, tasks, files, calendar }

class SearchResultItem {
  final String id;
  final String title;
  final String description;
  final String categoryName;
  final SearchCategory category;
  final String icon;
  final DateTime updatedAt;

  const SearchResultItem({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryName,
    required this.category,
    required this.icon,
    required this.updatedAt,
  });
}

class GlobalSearchIndexer {
  /// Match multi-source entities against a search query string and optional category filter
  List<SearchResultItem> search({
    required String query,
    SearchCategory categoryFilter = SearchCategory.all,
    List<SpaceEntity> spaces = const [],
    List<NoteEntity> notes = const [],
    List<TaskEntity> tasks = const [],
    List<FileEntity> files = const [],
    List<CalendarEventEntity> events = const [],
  }) {
    if (query.trim().isEmpty) return const [];
    final q = query.toLowerCase().trim();
    final results = <SearchResultItem>[];

    // Search Spaces
    if (categoryFilter == SearchCategory.all || categoryFilter == SearchCategory.spaces) {
      for (final s in spaces) {
        if (s.name.toLowerCase().contains(q) || s.description.toLowerCase().contains(q)) {
          results.add(SearchResultItem(
            id: s.id,
            title: s.name,
            description: s.description.isEmpty ? 'Space • ${s.category.name}' : s.description,
            categoryName: 'Space',
            category: SearchCategory.spaces,
            icon: s.icon,
            updatedAt: s.updatedAt,
          ));
        }
      }
    }

    // Search Notes
    if (categoryFilter == SearchCategory.all || categoryFilter == SearchCategory.notes) {
      for (final n in notes) {
        if (n.title.toLowerCase().contains(q) || n.content.toLowerCase().contains(q)) {
          results.add(SearchResultItem(
            id: n.id,
            title: n.title,
            description: n.content,
            categoryName: 'Note',
            category: SearchCategory.notes,
            icon: '📝',
            updatedAt: n.updatedAt,
          ));
        }
      }
    }

    // Search Tasks
    if (categoryFilter == SearchCategory.all || categoryFilter == SearchCategory.tasks) {
      for (final t in tasks) {
        if (t.title.toLowerCase().contains(q) || t.description.toLowerCase().contains(q)) {
          results.add(SearchResultItem(
            id: t.id,
            title: t.title,
            description: t.description.isEmpty ? 'Task • Status: ${t.status.name}' : t.description,
            categoryName: 'Task',
            category: SearchCategory.tasks,
            icon: '✅',
            updatedAt: t.updatedAt,
          ));
        }
      }
    }

    // Search Files
    if (categoryFilter == SearchCategory.all || categoryFilter == SearchCategory.files) {
      for (final f in files) {
        if (f.name.toLowerCase().contains(q) || f.tags.any((tag) => tag.toLowerCase().contains(q))) {
          results.add(SearchResultItem(
            id: f.id,
            title: f.name,
            description: 'File • ${f.extension.toUpperCase()} • ${(f.sizeBytes / 1024).toStringAsFixed(1)} KB',
            categoryName: 'File',
            category: SearchCategory.files,
            icon: '📁',
            updatedAt: f.updatedAt,
          ));
        }
      }
    }

    // Search Calendar Events
    if (categoryFilter == SearchCategory.all || categoryFilter == SearchCategory.calendar) {
      for (final e in events) {
        if (e.title.toLowerCase().contains(q) || e.description.toLowerCase().contains(q) || e.location.toLowerCase().contains(q)) {
          results.add(SearchResultItem(
            id: e.id,
            title: e.title,
            description: e.description.isEmpty ? 'Event • ${e.location}' : e.description,
            categoryName: 'Event',
            category: SearchCategory.calendar,
            icon: '📅',
            updatedAt: e.updatedAt,
          ));
        }
      }
    }

    // Sort by most recently updated
    results.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return results;
  }
}
