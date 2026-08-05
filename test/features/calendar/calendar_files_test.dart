import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/calendar_event_entity.dart';
import 'package:vysera/core/domain/entities/file_entity.dart';

void main() {
  group('Phase 26-28 Calendar & Files Unit Tests', () {
    test('CalendarEventEntity serialization roundtrip', () {
      final now = DateTime.now();
      final event = CalendarEventEntity(
        id: 'evt_1',
        title: 'Q4 Strategy Review',
        description: 'Reviewing Phase 26 deliverables',
        startTime: now,
        endTime: now.add(const Duration(hours: 1)),
        isAllDay: false,
        location: 'Local Workspace',
        spaceId: 'spc_1',
        createdAt: now,
        updatedAt: now,
      );

      final json = event.toJson();
      expect(json['id'], equals('evt_1'));
      expect(json['title'], equals('Q4 Strategy Review'));
      expect(json['isAllDay'], equals(false));

      final restored = CalendarEventEntity.fromJson(json);
      expect(restored.id, equals(event.id));
      expect(restored.title, equals(event.title));
      expect(restored.location, equals(event.location));
    });

    test('FileEntity extension parsing and size calculation', () {
      final now = DateTime.now();
      final file = FileEntity(
        id: 'file_1',
        name: 'Vysera_Architecture.pdf',
        storagePath: '/local/documents/Vysera_Architecture.pdf',
        extension: 'pdf',
        sizeBytes: 2048576, // ~2.0 MB
        spaceId: 'spc_1',
        tags: const ['docs', 'architecture'],
        createdAt: now,
        updatedAt: now,
      );

      final json = file.toJson();
      expect(json['id'], equals('file_1'));
      expect(json['extension'], equals('pdf'));

      final restored = FileEntity.fromJson(json);
      expect(restored.id, equals(file.id));
      expect(restored.name, equals(file.name));
      expect(restored.sizeBytes, equals(file.sizeBytes));
      expect(restored.tags.contains('architecture'), equals(true));
    });
  });
}
