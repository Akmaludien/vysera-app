import 'package:flutter/material.dart';

class NoteEditorView extends StatefulWidget {
  final String initialTitle;
  final String initialContent;
  final ValueChanged<String>? onTitleChanged;
  final ValueChanged<String>? onContentChanged;
  final VoidCallback? onSave;

  const NoteEditorView({
    super.key,
    this.initialTitle = '',
    this.initialContent = '',
    this.onTitleChanged,
    this.onContentChanged,
    this.onSave,
  });

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  bool _isPreviewMode = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _contentController = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Editor Toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  _isPreviewMode ? Icons.edit_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
                tooltip: _isPreviewMode ? 'Edit Mode' : 'Preview Mode',
                onPressed: () {
                  setState(() {
                    _isPreviewMode = !_isPreviewMode;
                  });
                },
              ),
              const VerticalDivider(indent: 8, endIndent: 8),
              IconButton(
                icon: const Icon(Icons.format_bold_rounded, size: 20),
                tooltip: 'Bold',
                onPressed: () => _insertMarkdown('**', '**'),
              ),
              IconButton(
                icon: const Icon(Icons.format_italic_rounded, size: 20),
                tooltip: 'Italic',
                onPressed: () => _insertMarkdown('*', '*'),
              ),
              IconButton(
                icon: const Icon(Icons.title_rounded, size: 20),
                tooltip: 'Heading',
                onPressed: () => _insertMarkdown('# ', ''),
              ),
              IconButton(
                icon: const Icon(Icons.format_list_bulleted_rounded, size: 20),
                tooltip: 'List',
                onPressed: () => _insertMarkdown('- ', ''),
              ),
              const Spacer(),
              if (widget.onSave != null)
                FilledButton.icon(
                  onPressed: widget.onSave,
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Save'),
                ),
            ],
          ),
        ),

        // Title Input
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _titleController,
            onChanged: widget.onTitleChanged,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            decoration: const InputDecoration(
              hintText: 'Note Title...',
              border: InputBorder.none,
            ),
          ),
        ),

        const Divider(height: 1),

        // Content Area (Editor vs Preview)
        Expanded(
          child: _isPreviewMode
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(
                    _contentController.text.isEmpty
                        ? '*No content to preview*'
                        : _contentController.text,
                    style: theme.textTheme.bodyLarge,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _contentController,
                    onChanged: widget.onContentChanged,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: theme.textTheme.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: 'Start writing markdown note...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  void _insertMarkdown(String prefix, String suffix) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    if (selection.start < 0) return;

    final newText = text.replaceRange(selection.start, selection.end, '$prefix$suffix');
    _contentController.text = newText;
    _contentController.selection = TextSelection.collapsed(
      offset: selection.start + prefix.length,
    );
    if (widget.onContentChanged != null) {
      widget.onContentChanged!(newText);
    }
  }
}
