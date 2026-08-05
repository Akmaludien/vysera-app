import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/shared.dart';
import '../providers/notes_providers.dart';

class NoteDetailScreen extends ConsumerWidget {
  final String? noteId;

  const NoteDetailScreen({
    super.key,
    this.noteId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesNotifierProvider);
    final note = state.notes.firstWhere(
      (n) => n.id == noteId,
      orElse: () => state.selectedNote ?? state.notes.first,
    );

    return SingleChildScrollView(
      child: AdaptivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                VyseraIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back to Notes List',
                  onPressed: () => context.go('/notes'),
                ),
                const SizedBox(width: 8.0),
                Text('Note Reader', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16.0),
            VyseraSectionCard(
              title: note.title,
              subtitle: 'Last updated: ${note.updatedAt.toIso8601String().substring(0, 10)}',
              trailing: note.isPinned ? const VyseraBadge(label: 'PINNED', variant: VyseraBadgeVariant.warning) : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (note.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 6.0,
                      children: note.tags.map((t) => VyseraTag(label: t)).toList(),
                    ),
                    const SizedBox(height: 12.0),
                  ],
                  Text(
                    note.content.isEmpty ? 'No content provided.' : note.content,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
