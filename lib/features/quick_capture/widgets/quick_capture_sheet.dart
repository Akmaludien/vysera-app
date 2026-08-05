import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/space_entity.dart';
import '../../../core/domain/entities/task_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../spaces/providers/spaces_providers.dart';
import '../providers/quick_capture_providers.dart';

class QuickCaptureSheet extends ConsumerStatefulWidget {
  const QuickCaptureSheet({super.key});

  static void show(BuildContext context) {
    if (Breakpoints.isDesktop(context)) {
      VyseraGenericModal.show(
        context,
        title: '⚡ Quick Capture Workspace Item',
        child: const QuickCaptureSheet(),
      );
    } else {
      VyseraBottomSheet.show(
        context,
        child: const QuickCaptureSheet(),
      );
    }
  }

  @override
  ConsumerState<QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends ConsumerState<QuickCaptureSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();
  final TextEditingController _locationController = TextEditingController(text: 'Google Meet');
  TaskPriority _selectedPriority = TaskPriority.medium;
  String? _selectedSpaceId;

  @override
  void initState() {
    super.initState();
    final activeSpace = ref.read(activeSpaceProvider);
    _selectedSpaceId = activeSpace?.id;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quickCaptureNotifierProvider);
    final spacesState = ref.watch(spacesNotifierProvider);
    final notifier = ref.read(quickCaptureNotifierProvider.notifier);

    final selectedType = state.selectedType;

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '⚡ Quick Capture',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12.0),

            // Capture Type Selector Chips
            Row(
              children: [
                VyseraChip(
                  label: '📋 Task',
                  isSelected: selectedType == QuickCaptureType.task,
                  onTap: () => notifier.setSelectedType(QuickCaptureType.task),
                ),
                const SizedBox(width: 8.0),
                VyseraChip(
                  label: '📝 Note',
                  isSelected: selectedType == QuickCaptureType.note,
                  onTap: () => notifier.setSelectedType(QuickCaptureType.note),
                ),
                const SizedBox(width: 8.0),
                VyseraChip(
                  label: '📅 Event',
                  isSelected: selectedType == QuickCaptureType.event,
                  onTap: () => notifier.setSelectedType(QuickCaptureType.event),
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // Title Field
            VyseraTextField(
              label: 'Title',
              placeholder: selectedType == QuickCaptureType.task
                  ? 'e.g. Finalize Bento Grid Mockup...'
                  : selectedType == QuickCaptureType.note
                      ? 'e.g. Architecture Decisions...'
                      : 'e.g. Q4 Alignment Sync...',
              controller: _titleController,
            ),
            const SizedBox(height: 12.0),

            // Description / Content Field
            VyseraTextField(
              label: selectedType == QuickCaptureType.note ? 'Note Content' : 'Description',
              placeholder: 'Add details or context...',
              controller: _descController,
              maxLines: 3,
            ),
            const SizedBox(height: 12.0),

            // Specific Fields according to selectedType
            if (selectedType == QuickCaptureType.note) ...[
              VyseraTextField(
                label: 'Tags (comma-separated)',
                placeholder: 'architecture, flutter, design',
                controller: _tagsController,
              ),
              const SizedBox(height: 12.0),
            ] else if (selectedType == QuickCaptureType.task) ...[
              VyseraDropdown<TaskPriority>(
                label: 'Priority Level',
                value: _selectedPriority,
                items: const [
                  DropdownMenuItem(value: TaskPriority.low, child: Text('Low Priority 🟢')),
                  DropdownMenuItem(value: TaskPriority.medium, child: Text('Medium Priority 🟡')),
                  DropdownMenuItem(value: TaskPriority.high, child: Text('High Priority 🟠')),
                  DropdownMenuItem(value: TaskPriority.urgent, child: Text('Urgent 🔴')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedPriority = val);
                },
              ),
              const SizedBox(height: 12.0),
            ] else if (selectedType == QuickCaptureType.event) ...[
              VyseraTextField(
                label: 'Meeting Location / Link',
                placeholder: 'Google Meet, Zoom, Office...',
                controller: _locationController,
              ),
              const SizedBox(height: 12.0),
            ],

            // Target Space Dropdown
            VyseraDropdown<String>(
              label: 'Target Space Context',
              value: _selectedSpaceId ?? (spacesState.spaces.isNotEmpty ? spacesState.spaces.first.id : 'spc_q4_strategy'),
              items: spacesState.spaces
                  .map((SpaceEntity s) => DropdownMenuItem(value: s.id, child: Text('${s.icon} ${s.name}')))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedSpaceId = val);
              },
            ),
            const SizedBox(height: 20.0),

            // Action Button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8.0),
                VyseraButton(
                  label: selectedType == QuickCaptureType.task
                      ? 'Save as Task'
                      : selectedType == QuickCaptureType.note
                          ? 'Save as Note'
                          : 'Save as Event',
                  icon: Icons.check,
                  onPressed: () async {
                    final title = _titleController.text.trim();
                    if (title.isEmpty) {
                      VyseraToastService.show(context, message: 'Title is required', type: VyseraToastType.warning);
                      return;
                    }

                    bool ok = false;

                    if (selectedType == QuickCaptureType.task) {
                      ok = await notifier.createTask(
                        title: title,
                        description: _descController.text.trim(),
                        spaceId: _selectedSpaceId,
                        priority: _selectedPriority,
                      );
                    } else if (selectedType == QuickCaptureType.note) {
                      final tags = _tagsController.text
                          .split(',')
                          .map((t) => t.trim())
                          .where((t) => t.isNotEmpty)
                          .toList();
                      ok = await notifier.createNote(
                        title: title,
                        content: _descController.text.trim(),
                        spaceId: _selectedSpaceId,
                        tags: tags,
                      );
                    } else if (selectedType == QuickCaptureType.event) {
                      ok = await notifier.createEvent(
                        title: title,
                        description: _descController.text.trim(),
                        spaceId: _selectedSpaceId,
                        startTime: DateTime.now().add(const Duration(hours: 1)),
                        endTime: DateTime.now().add(const Duration(hours: 2)),
                        location: _locationController.text.trim(),
                      );
                    }

                    if (context.mounted && ok) {
                      Navigator.of(context).pop();
                      VyseraToastService.show(
                        context,
                        message: 'Quick Capture saved successfully!',
                        type: VyseraToastType.success,
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
