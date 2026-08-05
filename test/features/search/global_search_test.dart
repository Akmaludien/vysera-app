import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/space_entity.dart';
import 'package:vysera/core/domain/entities/note_entity.dart';
import 'package:vysera/core/domain/entities/task_entity.dart';
import 'package:vysera/core/services/search/global_search_indexer.dart';

void main() {
  group('Phase 29-30 Global Search Indexer Unit Tests', () {
    final indexer = GlobalSearchIndexer();
    final now = DateTime.now();

    final testSpace = SpaceEntity(
      id: 'spc_1',
      name: 'Product Design Space',
      description: 'UX design tokens',
      createdAt: now,
      updatedAt: now,
    );

    final testNote = NoteEntity(
      id: 'n1',
      title: 'UI Design Guidelines',
      content: 'Material 3 component tokens',
      createdAt: now,
      updatedAt: now,
    );

    final testTask = TaskEntity(
      id: 't1',
      title: 'Fix Design Token Spacing',
      status: TaskStatus.todo,
      createdAt: now,
      updatedAt: now,
    );

    test('GlobalSearchIndexer returns empty list for blank query', () {
      final results = indexer.search(query: '   ');
      expect(results.isEmpty, equals(true));
    });

    test('GlobalSearchIndexer matches query across spaces, notes, and tasks', () {
      final results = indexer.search(
        query: 'Design',
        spaces: [testSpace],
        notes: [testNote],
        tasks: [testTask],
      );

      expect(results.length, equals(3));
    });

    test('GlobalSearchIndexer filters results by category correctly', () {
      final results = indexer.search(
        query: 'Design',
        categoryFilter: SearchCategory.notes,
        spaces: [testSpace],
        notes: [testNote],
        tasks: [testTask],
      );

      expect(results.length, equals(1));
      expect(results.first.category, equals(SearchCategory.notes));
      expect(results.first.title, equals('UI Design Guidelines'));
    });
  });
}
