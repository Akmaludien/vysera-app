import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/space_entity.dart';
import '../../../core/domain/usecases/space_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';

final createSpaceUseCaseProvider = Provider((ref) => CreateSpaceUseCase(ref.watch(spaceRepoProvider)));
final updateSpaceUseCaseProvider = Provider((ref) => UpdateSpaceUseCase(ref.watch(spaceRepoProvider)));
final deleteSpaceUseCaseProvider = Provider((ref) => DeleteSpaceUseCase(ref.watch(spaceRepoProvider)));
final setActiveSpaceUseCaseProvider = Provider((ref) => SetActiveSpaceUseCase(ref.watch(spaceRepoProvider)));
final getActiveSpaceUseCaseProvider = Provider((ref) => GetActiveSpaceUseCase(ref.watch(spaceRepoProvider)));

// --- Spaces Module State Model ---
class SpacesState {
  final List<SpaceEntity> spaces;
  final String searchQuery;
  final String selectedCategory; // 'all' | 'work' | 'personal' | 'study'
  final bool isLoading;
  final String? error;

  const SpacesState({
    this.spaces = const [],
    this.searchQuery = '',
    this.selectedCategory = 'all',
    this.isLoading = false,
    this.error,
  });

  List<SpaceEntity> get filteredSpaces {
    return spaces.where((s) {
      final matchesSearch = s.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          s.description.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesCategory = selectedCategory == 'all' || s.category.name == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  SpacesState copyWith({
    List<SpaceEntity>? spaces,
    String? searchQuery,
    String? selectedCategory,
    bool? isLoading,
    String? error,
  }) {
    return SpacesState(
      spaces: spaces ?? this.spaces,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// --- Spaces Controller Notifier ---
class SpacesNotifier extends StateNotifier<SpacesState> {
  final Ref ref;

  SpacesNotifier(this.ref) : super(const SpacesState()) {
    loadSpaces();
  }

  Future<void> loadSpaces() async {
    state = state.copyWith(isLoading: true, error: null);
    final getUseCase = ref.read(getSpacesUseCaseProvider);
    final activeUseCase = ref.read(getActiveSpaceUseCaseProvider);

    final res = await getUseCase.execute();
    final activeRes = await activeUseCase.execute();

    if (res.isSuccess) {
      final list = res.valueOrNull ?? [];
      state = state.copyWith(spaces: list, isLoading: false);
      if (activeRes.isSuccess && activeRes.valueOrNull != null) {
        ref.read(activeSpaceProvider.notifier).state = activeRes.valueOrNull;
      } else if (ref.read(activeSpaceProvider) == null && list.isNotEmpty) {
        ref.read(activeSpaceProvider.notifier).state = list.first;
      }
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSelectedCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  Future<bool> createSpace({
    required String name,
    required String description,
    required String icon,
    required String color,
    required SpaceCategory category,
    bool isFeatured = false,
  }) async {
    final createUseCase = ref.read(createSpaceUseCaseProvider);
    final newSpace = SpaceEntity(
      id: 'spc_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      icon: icon.isEmpty ? '🚀' : icon,
      color: color.isEmpty ? '#4F46E5' : color,
      category: category,
      isFeatured: isFeatured,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final res = await createUseCase.execute(newSpace);
    if (res.isSuccess) {
      await loadSpaces();
      return true;
    }
    return false;
  }

  Future<bool> updateSpace(SpaceEntity space) async {
    final updateUseCase = ref.read(updateSpaceUseCaseProvider);
    final res = await updateUseCase.execute(space);
    if (res.isSuccess) {
      await loadSpaces();
      if (ref.read(activeSpaceProvider)?.id == space.id) {
        ref.read(activeSpaceProvider.notifier).state = space;
      }
      return true;
    }
    return false;
  }

  Future<bool> deleteSpace(String spaceId) async {
    final deleteUseCase = ref.read(deleteSpaceUseCaseProvider);
    final res = await deleteUseCase.execute(spaceId);
    if (res.isSuccess) {
      await loadSpaces();
      if (ref.read(activeSpaceProvider)?.id == spaceId) {
        final remaining = state.spaces;
        ref.read(activeSpaceProvider.notifier).state = remaining.isNotEmpty ? remaining.first : null;
      }
      return true;
    }
    return false;
  }

  Future<void> setActiveSpace(SpaceEntity space) async {
    final setActiveUseCase = ref.read(setActiveSpaceUseCaseProvider);
    await setActiveUseCase.execute(space.id);
    ref.read(activeSpaceProvider.notifier).state = space;
  }
}

final spacesNotifierProvider = StateNotifierProvider<SpacesNotifier, SpacesState>((ref) {
  return SpacesNotifier(ref);
});
