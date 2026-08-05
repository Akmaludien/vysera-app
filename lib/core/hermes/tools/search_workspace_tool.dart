import '../../domain/repositories/search_repository.dart';
import 'hermes_tool_interface.dart';

class SearchWorkspaceTool implements HermesTool {
  final SearchRepository searchRepo;

  SearchWorkspaceTool(this.searchRepo);

  @override
  String get name => 'SearchWorkspaceTool';

  @override
  String get description => 'Searches tasks, notes, files, spaces, and calendar events matching a query string.';

  @override
  Map<String, dynamic> get parameters => {
        'query': 'String (Search query term)',
      };

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    final query = args['query'] as String? ?? '';
    final results = await searchRepo.search(query: query);
    return results.map((r) => {
      'id': r.id,
      'title': r.title,
      'snippet': r.snippet,
      'type': r.type.name,
      'spaceName': r.spaceName,
    }).toList();
  }
}
