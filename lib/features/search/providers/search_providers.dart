import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/search_result_entity.dart';
import '../../../core/domain/usecases/search_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';

final searchUseCaseProvider = Provider((ref) => SearchUseCase(ref.watch(searchRepoProvider)));

class SearchState {
  final String query;
  final SearchResultType? typeFilter;
  final List<SearchResultEntity> results;
  final List<String> recentSearches;
  final bool isLoading;
  final String? error;

  const SearchState({
    this.query = '',
    this.typeFilter,
    this.results = const [],
    this.recentSearches = const ['Blueprint', 'Strategy', 'Habits'],
    this.isLoading = false,
    this.error,
  });

  SearchState copyWith({
    String? query,
    SearchResultType? typeFilter,
    bool clearTypeFilter = false,
    List<SearchResultEntity>? results,
    List<String>? recentSearches,
    bool? isLoading,
    String? error,
  }) {
    return SearchState(
      query: query ?? this.query,
      typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
      results: results ?? this.results,
      recentSearches: recentSearches ?? this.recentSearches,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final Ref ref;
  Timer? _debounceTimer;

  SearchNotifier(this.ref) : super(const SearchState());

  void setQuery(String q) {
    state = state.copyWith(query: q);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      performSearch();
    });
  }

  void setTypeFilter(SearchResultType? type) {
    if (state.typeFilter == type) {
      state = state.copyWith(clearTypeFilter: true);
    } else {
      state = state.copyWith(typeFilter: type);
    }
    performSearch();
  }

  Future<void> executeSearch([String? term]) async {
    if (term != null) {
      state = state.copyWith(query: term);
      addRecentSearch(term);
    }
    await performSearch();
  }

  Future<void> performSearch() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final useCase = ref.read(searchUseCaseProvider);

    final res = await useCase.execute(
      query: state.query,
      spaceId: activeSpace?.id,
      typeFilter: state.typeFilter,
    );

    if (res.isSuccess) {
      state = state.copyWith(
        results: res.valueOrNull ?? [],
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  void addRecentSearch(String term) {
    if (term.trim().isEmpty) return;
    final updated = List<String>.from(state.recentSearches);
    updated.remove(term.trim());
    updated.insert(0, term.trim());
    if (updated.length > 5) updated.removeLast();
    state = state.copyWith(recentSearches: updated);
  }

  void clearRecentSearches() {
    state = state.copyWith(recentSearches: const []);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

final searchNotifierProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref);
});
