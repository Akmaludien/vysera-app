import 'package:flutter/material.dart';
import '../../../core/services/search/global_search_indexer.dart';

class GlobalSearchDialog extends StatefulWidget {
  final List<SearchResultItem> initialResults;
  final ValueChanged<String>? onQueryChanged;
  final ValueChanged<SearchCategory>? onCategoryChanged;
  final ValueChanged<SearchResultItem>? onResultTap;

  const GlobalSearchDialog({
    super.key,
    this.initialResults = const [],
    this.onQueryChanged,
    this.onCategoryChanged,
    this.onResultTap,
  });

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const GlobalSearchDialog(),
    );
  }

  @override
  State<GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends State<GlobalSearchDialog> {
  final TextEditingController _queryController = TextEditingController();
  SearchCategory _selectedCategory = SearchCategory.all;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 600,
        height: 500,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Input Header
            TextField(
              controller: _queryController,
              autofocus: true,
              onChanged: widget.onQueryChanged,
              style: theme.textTheme.titleMedium,
              decoration: InputDecoration(
                hintText: 'Search across notes, tasks, files, calendar...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _queryController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _queryController.clear();
                          if (widget.onQueryChanged != null) widget.onQueryChanged!('');
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: SearchCategory.values.map((cat) {
                  final isSelected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(cat.name.toUpperCase()),
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                        if (widget.onCategoryChanged != null) {
                          widget.onCategoryChanged!(cat);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 20),

            // Search Results List
            Expanded(
              child: widget.initialResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 44,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _queryController.text.isEmpty
                                ? 'Type to start searching...'
                                : 'No matching results found',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: widget.initialResults.length,
                      itemBuilder: (context, index) {
                        final item = widget.initialResults[index];
                        return ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          leading: Text(item.icon, style: const TextStyle(fontSize: 20)),
                          title: Text(
                            item.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            item.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.categoryName.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            if (widget.onResultTap != null) widget.onResultTap!(item);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
