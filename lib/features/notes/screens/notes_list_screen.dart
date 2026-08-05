import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/note_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../providers/notes_providers.dart';

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  void _openCreateOrEditNoteDialog(BuildContext context, WidgetRef ref, [NoteEntity? noteToEdit]) {
    final titleController = TextEditingController(text: noteToEdit?.title ?? '');
    final contentController = TextEditingController(text: noteToEdit?.content ?? '');
    final tagsController = TextEditingController(text: noteToEdit?.tags.join(', ') ?? '');
    bool isPinned = noteToEdit?.isPinned ?? false;

    VyseraGenericModal.show(
      context,
      title: noteToEdit == null ? '📝 Create New Note' : '✏️ Edit Note',
      child: StatefulBuilder(
        builder: (ctx, setStateModal) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VyseraTextField(
                label: 'Note Title',
                placeholder: 'e.g. Architecture Principles...',
                controller: titleController,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Content',
                placeholder: 'Write thoughts, specifications, or details...',
                controller: contentController,
                maxLines: 5,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Tags (comma separated)',
                placeholder: 'architecture, flutter, ideas',
                controller: tagsController,
              ),
              const SizedBox(height: 12.0),
              VyseraSwitch(
                label: 'Pin Note to Top',
                value: isPinned,
                onChanged: (val) => setStateModal(() => isPinned = val),
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        VyseraButton(
          label: noteToEdit == null ? 'Create Note' : 'Save Changes',
          onPressed: () async {
            final title = titleController.text.trim();
            final content = contentController.text.trim();
            final tagsRaw = tagsController.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();

            Navigator.of(context).pop();
            final notifier = ref.read(notesNotifierProvider.notifier);

            if (noteToEdit == null) {
              await notifier.createNote(
                NoteEntity(
                  id: 'note_${DateTime.now().millisecondsSinceEpoch}',
                  title: title,
                  content: content,
                  tags: tagsRaw,
                  isPinned: isPinned,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
              );
              if (context.mounted) {
                VyseraToastService.show(context, message: 'Note created successfully!', type: VyseraToastType.success);
              }
            } else {
              final updated = NoteEntity(
                id: noteToEdit.id,
                title: title.isEmpty ? 'Untitled Note' : title,
                content: content,
                spaceId: noteToEdit.spaceId,
                tags: tagsRaw,
                isPinned: isPinned,
                createdAt: noteToEdit.createdAt,
                updatedAt: DateTime.now(),
              );
              await notifier.updateNote(updated);
              if (context.mounted) {
                VyseraToastService.show(context, message: 'Note updated!', type: VyseraToastType.success);
              }
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesNotifierProvider);
    final activeSpace = ref.watch(activeSpaceProvider);
    final isDesktopOrTablet = !Breakpoints.isMobile(context);

    // Filter Notes by Active Space
    ref.listen(activeSpaceProvider, (prev, next) {
      ref.read(notesNotifierProvider.notifier).loadNotes();
    });

    if (state.isLoading) {
      return const AdaptivePadding(
        child: VyseraSkeletonLoader(height: 250.0),
      );
    }

    if (state.error != null) {
      return AdaptivePadding(
        child: VyseraErrorState(
          message: state.error!,
          onRetry: () => ref.read(notesNotifierProvider.notifier).loadNotes(),
        ),
      );
    }

    Widget notesListWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- HEADER BAR ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📝 Knowledge Notes', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 4.0),
                Text(
                  activeSpace != null
                      ? 'Filtered by Space: ${activeSpace.icon} ${activeSpace.name}'
                      : 'All Workspace Notes',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            VyseraButton(
              label: 'New Note',
              icon: Icons.add,
              onPressed: () => _openCreateOrEditNoteDialog(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 20.0),

        // --- SEARCH & TAG FILTERS ---
        VyseraSearchField(
          placeholder: 'Search notes by title or content...',
          onChanged: (val) => ref.read(notesNotifierProvider.notifier).setSearchQuery(val),
        ),
        const SizedBox(height: 12.0),
        if (state.availableTags.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                VyseraChip(
                  label: 'All Tags',
                  isSelected: state.selectedTag == 'all',
                  onTap: () => ref.read(notesNotifierProvider.notifier).setSelectedTag('all'),
                ),
                const SizedBox(width: 8.0),
                ...state.availableTags.map((tag) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: VyseraChip(
                      label: '#$tag',
                      isSelected: state.selectedTag == tag,
                      onTap: () => ref.read(notesNotifierProvider.notifier).setSelectedTag(tag),
                    ),
                  );
                }),
              ],
            ),
          ),
        const SizedBox(height: 16.0),

        // --- LIST OF NOTES ---
        if (state.filteredNotes.isEmpty)
          VyseraEmptyState(
            icon: Icons.description_outlined,
            title: 'No Notes Found',
            description: 'No notes match your search or filter in "${activeSpace?.name ?? 'All Spaces'}".',
            ctaLabel: 'Create New Note',
            onCtaPressed: () => _openCreateOrEditNoteDialog(context, ref),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.filteredNotes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12.0),
            itemBuilder: (context, index) {
              final note = state.filteredNotes[index];
              final isSelected = state.selectedNote?.id == note.id;

              return VyseraCard(
                isBento: false,
                onTap: () {
                  ref.read(notesNotifierProvider.notifier).selectNote(note);
                  if (Breakpoints.isMobile(context)) {
                    context.go('/note-detail?id=${note.id}');
                  }
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Text(
                                note.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.0,
                                  color: isSelected ? Theme.of(context).colorScheme.primary : null,
                                ),
                              ),
                              if (note.isPinned) ...[
                                const SizedBox(width: 8.0),
                                const Icon(Icons.push_pin, size: 16.0, color: Colors.amber),
                              ],
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                                size: 18.0,
                                color: note.isPinned ? Colors.amber : Colors.grey,
                              ),
                              tooltip: note.isPinned ? 'Unpin Note' : 'Pin Note',
                              onPressed: () async {
                                await ref.read(notesNotifierProvider.notifier).togglePinNote(note.id);
                                if (context.mounted) {
                                  VyseraToastService.show(
                                    context,
                                    message: note.isPinned ? 'Note unpinned' : 'Note pinned to top!📌',
                                    type: VyseraToastType.info,
                                  );
                                }
                              },
                            ),
                            VyseraIconButton(
                              icon: Icons.edit_outlined,
                              size: 18.0,
                              onPressed: () => _openCreateOrEditNoteDialog(context, ref, note),
                            ),
                            VyseraIconButton(
                              icon: Icons.delete_outline,
                              size: 18.0,
                              onPressed: () {
                                VyseraDeleteDialog.show(
                                  context,
                                  itemName: note.title,
                                  onDelete: () async {
                                    await ref.read(notesNotifierProvider.notifier).deleteNote(note.id);
                                    if (context.mounted) {
                                      VyseraToastService.show(context, message: 'Note deleted', type: VyseraToastType.info);
                                    }
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                    Text(
                      note.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    if (note.tags.isNotEmpty) ...[
                      const SizedBox(height: 8.0),
                      Wrap(
                        spacing: 4.0,
                        children: note.tags.map((t) => VyseraTag(label: t)).toList(),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );

    // DESKTOP & TABLET MASTER-DETAIL LAYOUT
    if (isDesktopOrTablet) {
      final selectedNote = state.selectedNote;

      return AdaptivePadding(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Panel (Notes List)
            Expanded(
              flex: 4,
              child: SingleChildScrollView(child: notesListWidget),
            ),
            const SizedBox(width: 24.0),
            // Right Panel (Note Editor & Detail View)
            Expanded(
              flex: 6,
              child: selectedNote == null
                  ? const VyseraEmptyState(
                      icon: Icons.article_outlined,
                      title: 'Select a Note',
                      description: 'Choose a note from the left list to read or edit.',
                    )
                  : VyseraSectionCard(
                      title: '📖 ${selectedNote.title}',
                      subtitle: 'Last updated: ${selectedNote.updatedAt.toIso8601String().substring(0, 10)}',
                      trailing: Row(
                        children: [
                          VyseraButton(
                            label: 'Edit Note',
                            icon: Icons.edit,
                            size: VyseraButtonSize.sm,
                            onPressed: () => _openCreateOrEditNoteDialog(context, ref, selectedNote),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (selectedNote.tags.isNotEmpty) ...[
                            Wrap(
                              spacing: 6.0,
                              children: selectedNote.tags.map((t) => VyseraTag(label: t)).toList(),
                            ),
                            const SizedBox(height: 12.0),
                          ],
                          Text(
                            selectedNote.content.isEmpty ? 'No content provided.' : selectedNote.content,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 24.0),
                          const VyseraDivider(),
                          const SizedBox(height: 12.0),
                          Row(
                            children: const [
                              Icon(Icons.attach_file, size: 16.0),
                              SizedBox(width: 4.0),
                              Text('Attachments (0 files linked)', style: TextStyle(fontSize: 12.0, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      );
    }

    // MOBILE SINGLE-COLUMN LAYOUT
    return SingleChildScrollView(
      child: AdaptivePadding(
        child: notesListWidget,
      ),
    );
  }
}
