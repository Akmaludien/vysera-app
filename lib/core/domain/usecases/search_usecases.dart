import '../../../shared/result.dart';
import '../entities/search_result_entity.dart';
import '../repositories/search_repository.dart';

class SearchUseCase {
  final SearchRepository repository;
  SearchUseCase(this.repository);

  Future<Result<List<SearchResultEntity>, Exception>> execute({
    required String query,
    String? spaceId,
    SearchResultType? typeFilter,
  }) async {
    try {
      final results = await repository.search(
        query: query,
        spaceId: spaceId,
        typeFilter: typeFilter,
      );
      return Result.success(results);
    } catch (e) {
      return Result.failure(Exception('Search execution failed: $e'));
    }
  }
}
