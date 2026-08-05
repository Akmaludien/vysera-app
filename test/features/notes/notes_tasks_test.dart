import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/note_entity.dart';
import 'package:vysera/core/domain/entities/task_entity.dart';
import 'package:vysera/features/notes/providers/notes_providers.dart';
import 'package:vysera/features/tasks/providers/tasks_providers.dart';

void main() {
  group('Phase 24-25 Notes & Tasks Unit Tests', () {
    test('NoteEntity serialization roundtrip', () {
      final now = DateTime.now();
      final note = NoteEntity(
        id: 'note_1',
        title: 'Q4 Product Roadmap Notes',
        content: '# Features\n- Space management\n- Local DB',
        spaceId: 'spc_1',
        tags: const ['roadmap', 'strategy'],
        createdAt: now,
        updatedAt: now,
      );

      final json = note.toJson();
      expect(json['id'], equals('note_1'));
      expect(json['title'], equals('Q4 Product Roadmap Notes'));

      final restored = NoteEntity.fromJson(json);
      expect(restored.id, equals(note.id));
      expect(restored.title, equals(note.title));
      expect(restored.spaceId, equals(note.spaceId));
    });

    test('TaskEntity priority and status updates', () {
      final now = DateTime.now();
      final task = TaskEntity(
        id: 'task_1',
        title: 'Implement Notes & Tasks UI',
        description: 'Create NoteEditorView and TaskItemCard',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        spaceId: 'spc_1',
        createdAt: now,
        updatedAt: now,
      );

      final json = task.toJson();
      expect(json['id'], equals('task_1'));
      expect(json['status'], equals('todo'));

      final restored = TaskEntity.fromJson(json);
      expect(restored.id, equals(task.id));
      expect(restored.priority, equals(TaskPriority.high));
    });

    test('NotesState and TasksState search filtering logic', () {
      final now = DateTime.now();
      final note1 = NoteEntity(
        id: 'n1',
        title: 'Meeting Notes',
        content: 'Discussing Phase 24 deliverables',
        createdAt: now,
        updatedAt: now,
      );
      final note2 = NoteEntity(
        id: 'n2',
        title: 'Grocery List',
        content: 'Apples, Bananas, Milk',
        createdAt: now,
        updatedAt: now,
      );

      final notesState = NotesState(
        notes: [note1, note2],
        searchQuery: 'Meeting',
      );

      expect(notesState.filteredNotes.length, equals(1));
      expect(notesState.filteredNotes.first.id, equals('n1'));

      final task1 = TaskEntity(
        id: 't1',
        title: 'Fix Flutter analyze warnings',
        status: TaskStatus.todo,
        createdAt: now,
        updatedAt: now,
      );
      final task2 = TaskEntity(
        id: 't2',
        title: 'Buy coffee',
        status: TaskStatus.completed,
        createdAt: now,
        updatedAt: now,
      );

      final tasksState = TasksState(
        tasks: [task1, task2],
        selectedStatusFilter: 'completed',
      );

      expect(tasksState.filteredTasks.length, equals(1));
      expect(tasksState.filteredTasks.first.id, equals('t2'));
    });
  });
}
