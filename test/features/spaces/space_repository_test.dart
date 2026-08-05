import 'package:flutter_test/flutter_test.dart';
import 'package:vysera/core/domain/entities/space_entity.dart';
import 'package:vysera/features/spaces/providers/spaces_providers.dart';

void main() {
  group('Phase 23 Space Entity & State Tests', () {
    test('SpaceEntity serialization and deserialization roundtrip', () {
      final now = DateTime.now();
      final space = SpaceEntity(
        id: 'spc_test_1',
        name: 'Personal Projects',
        description: 'Testing space entity serialization',
        icon: '🎯',
        color: '#10B981',
        category: SpaceCategory.personal,
        isFeatured: true,
        createdAt: now,
        updatedAt: now,
      );

      final json = space.toJson();
      expect(json['id'], equals('spc_test_1'));
      expect(json['name'], equals('Personal Projects'));
      expect(json['category'], equals('personal'));

      final restored = SpaceEntity.fromJson(json);
      expect(restored.id, equals(space.id));
      expect(restored.name, equals(space.name));
      expect(restored.category, equals(space.category));
      expect(restored.isFeatured, equals(true));
    });

    test('SpacesState filtering logic matches category and search query', () {
      final now = DateTime.now();
      final space1 = SpaceEntity(
        id: 'spc_1',
        name: 'Flutter Architecture',
        description: 'Codebase refactoring',
        category: SpaceCategory.work,
        createdAt: now,
        updatedAt: now,
      );
      final space2 = SpaceEntity(
        id: 'spc_2',
        name: 'Fitness Plan',
        description: 'Health and workouts',
        category: SpaceCategory.personal,
        createdAt: now,
        updatedAt: now,
      );

      final state = SpacesState(
        spaces: [space1, space2],
        searchQuery: 'Flutter',
        selectedCategory: 'work',
      );

      final filtered = state.filteredSpaces;
      expect(filtered.length, equals(1));
      expect(filtered.first.id, equals('spc_1'));
    });
  });
}
