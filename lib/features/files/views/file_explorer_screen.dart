import 'package:flutter/material.dart';
import '../../../core/domain/entities/file_entity.dart';
import '../widgets/file_explorer_list_tile.dart';
import '../widgets/file_tag_chip.dart';

class FileExplorerScreen extends StatefulWidget {
  const FileExplorerScreen({super.key});

  @override
  State<FileExplorerScreen> createState() => _FileExplorerScreenState();
}

class _FileExplorerScreenState extends State<FileExplorerScreen> {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final mockFiles = [
      FileEntity(
        id: 'f1',
        name: 'Antigravity_Architecture.pdf',
        extension: 'pdf',
        storagePath: '/storage/vysera/docs/Antigravity_Architecture.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 2048576,
        tags: const ['Architecture', 'Core'],
        createdAt: now,
        updatedAt: now,
      ),
      FileEntity(
        id: 'f2',
        name: 'UI_Wireframes.png',
        extension: 'png',
        storagePath: '/storage/vysera/images/UI_Wireframes.png',
        mimeType: 'image/png',
        sizeBytes: 512000,
        tags: const ['Design', 'M3'],
        createdAt: now,
        updatedAt: now,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('File Explorer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tags Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: const [
                  FileTagChip(label: 'All Files'),
                  SizedBox(width: 8),
                  FileTagChip(label: 'Documents'),
                  SizedBox(width: 8),
                  FileTagChip(label: 'Images'),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: mockFiles.length,
              itemBuilder: (context, index) {
                return FileExplorerListTile(
                  file: mockFiles[index],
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
