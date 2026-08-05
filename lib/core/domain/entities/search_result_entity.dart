enum SearchResultType { space, task, note, file, calendar }

class SearchResultEntity {
  final String id;
  final String title;
  final String snippet;
  final SearchResultType type;
  final String? spaceId;
  final String spaceName;
  final String routeUrl;
  final double score;

  const SearchResultEntity({
    required this.id,
    required this.title,
    required this.snippet,
    required this.type,
    this.spaceId,
    required this.spaceName,
    required this.routeUrl,
    this.score = 1.0,
  });
}
