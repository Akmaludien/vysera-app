import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/usecases/productivity_usecases.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';

final getProductivityDashboardUseCaseProvider = Provider((ref) {
  return GetProductivityDashboardUseCase(
    taskRepo: ref.watch(taskRepoProvider),
    noteRepo: ref.watch(noteRepoProvider),
    fileRepo: ref.watch(fileRepoProvider),
    activityRepo: ref.watch(activityRepoProvider),
    conversationRepo: ref.watch(conversationRepoProvider),
    spaceRepo: ref.watch(spaceRepoProvider),
  );
});

final getWeeklyAnalyticsUseCaseProvider = Provider((ref) {
  return GetWeeklyAnalyticsUseCase(
    activityRepo: ref.watch(activityRepoProvider),
    taskRepo: ref.watch(taskRepoProvider),
  );
});

final calculateWorkspaceHealthUseCaseProvider = Provider((ref) {
  return CalculateWorkspaceHealthUseCase(
    spaceRepo: ref.watch(spaceRepoProvider),
    taskRepo: ref.watch(taskRepoProvider),
    noteRepo: ref.watch(noteRepoProvider),
  );
});

class ProductivityState {
  final Map<String, dynamic> dashboardSummary;
  final Map<String, dynamic> weeklyAnalytics;
  final Map<String, dynamic> workspaceScore;
  final bool isLoading;
  final String? error;

  const ProductivityState({
    this.dashboardSummary = const {},
    this.weeklyAnalytics = const {},
    this.workspaceScore = const {},
    this.isLoading = false,
    this.error,
  });

  ProductivityState copyWith({
    Map<String, dynamic>? dashboardSummary,
    Map<String, dynamic>? weeklyAnalytics,
    Map<String, dynamic>? workspaceScore,
    bool? isLoading,
    String? error,
  }) {
    return ProductivityState(
      dashboardSummary: dashboardSummary ?? this.dashboardSummary,
      weeklyAnalytics: weeklyAnalytics ?? this.weeklyAnalytics,
      workspaceScore: workspaceScore ?? this.workspaceScore,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProductivityNotifier extends StateNotifier<ProductivityState> {
  final Ref ref;

  ProductivityNotifier(this.ref) : super(const ProductivityState()) {
    loadProductivityData();
  }

  Future<void> loadProductivityData() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);

    final dashUseCase = ref.read(getProductivityDashboardUseCaseProvider);
    final weeklyUseCase = ref.read(getWeeklyAnalyticsUseCaseProvider);
    final healthUseCase = ref.read(calculateWorkspaceHealthUseCaseProvider);

    final resDash = await dashUseCase.execute(spaceId: activeSpace?.id);
    final resWeekly = await weeklyUseCase.execute(spaceId: activeSpace?.id);
    final resHealth = await healthUseCase.execute();

    if (resDash.isSuccess && resDash.valueOrNull != null) {
      state = state.copyWith(
        dashboardSummary: resDash.valueOrNull!,
        weeklyAnalytics: resWeekly.valueOrNull ?? {},
        workspaceScore: resHealth.valueOrNull ?? {},
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: resDash.errorOrNull.toString());
    }
  }

  Future<void> refresh() async {
    await loadProductivityData();
  }
}

final productivityNotifierProvider = StateNotifierProvider<ProductivityNotifier, ProductivityState>((ref) {
  return ProductivityNotifier(ref);
});
