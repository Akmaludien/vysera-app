import 'package:flutter/material.dart';
import '../../../core/domain/entities/space_entity.dart';
import '../widgets/space_list_tile.dart';

class SpaceListScreen extends StatefulWidget {
  const SpaceListScreen({super.key});

  @override
  State<SpaceListScreen> createState() => _SpaceListScreenState();
}

class _SpaceListScreenState extends State<SpaceListScreen> {
  SpaceCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final mockSpaces = [
      SpaceEntity(
        id: 's1',
        name: 'Vysera Core Engineering',
        category: SpaceCategory.work,
        createdAt: now,
        updatedAt: now,
      ),
      SpaceEntity(
        id: 's2',
        name: 'Personal Second Brain',
        category: SpaceCategory.personal,
        createdAt: now,
        updatedAt: now,
      ),
      SpaceEntity(
        id: 's3',
        name: 'AI & Systems Research',
        category: SpaceCategory.study,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final filtered = _selectedCategory == null
        ? mockSpaces
        : mockSpaces.where((s) => s.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spaces Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips Row
          Padding(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Work'),
                    selected: _selectedCategory == SpaceCategory.work,
                    onSelected: (_) => setState(() => _selectedCategory = SpaceCategory.work),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Personal'),
                    selected: _selectedCategory == SpaceCategory.personal,
                    onSelected: (_) => setState(() => _selectedCategory = SpaceCategory.personal),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Study'),
                    selected: _selectedCategory == SpaceCategory.study,
                    onSelected: (_) => setState(() => _selectedCategory = SpaceCategory.study),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                return SpaceListTile(
                  space: filtered[index],
                  onTap: () {},
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
