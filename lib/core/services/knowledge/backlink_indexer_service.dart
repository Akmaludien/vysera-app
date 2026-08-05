import 'obsidian_markdown_parser.dart';

class GraphNode {
  final String title;
  final Set<String> outgoingLinks;
  final Set<String> incomingLinks;

  GraphNode({
    required this.title,
    Set<String>? outgoingLinks,
    Set<String>? incomingLinks,
  })  : outgoingLinks = outgoingLinks ?? {},
        incomingLinks = incomingLinks ?? {};
}

class BacklinkIndexerService {
  final ObsidianMarkdownParser parser;
  final Map<String, GraphNode> _graph = {};

  BacklinkIndexerService(this.parser);

  void indexNote(String title, String content) {
    final outgoing = parser.extractWikiLinks(content);
    final node = _graph.putIfAbsent(title, () => GraphNode(title: title));

    for (final target in outgoing) {
      node.outgoingLinks.add(target);
      final targetNode = _graph.putIfAbsent(target, () => GraphNode(title: target));
      targetNode.incomingLinks.add(title);
    }
  }

  GraphNode? getNode(String title) => _graph[title];

  int get nodeCount => _graph.length;
}
