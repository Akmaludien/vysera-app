import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/profile_entity.dart';
import '../../../core/domain/usecases/profile_usecases.dart';
import '../../today/providers/today_dashboard_providers.dart';

final getProfileUseCaseProvider = Provider((ref) => GetProfileUseCase(ref.watch(profileRepoProvider)));
final updateProfileUseCaseProvider = Provider((ref) => UpdateProfileUseCase(ref.watch(profileRepoProvider)));
final getProfileSummaryUseCaseProvider = Provider((ref) => GetProfileSummaryUseCase(ref.watch(profileRepoProvider)));

class ProfileState {
  final ProfileEntity profile;
  final Map<String, dynamic> summary;
  final bool isLoading;
  final String? error;

  const ProfileState({
    required this.profile,
    this.summary = const {},
    this.isLoading = false,
    this.error,
  });

  ProfileState copyWith({
    ProfileEntity? profile,
    Map<String, dynamic>? summary,
    bool? isLoading,
    String? error,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final Ref ref;

  ProfileNotifier(this.ref)
      : super(ProfileState(
          profile: ProfileEntity(
            id: 'user_akmal_profile',
            name: 'Akmal',
            email: 'akmal@vysera.app',
            avatarUrl: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Akmal',
            role: 'Workspace Architect & Lead Engineer',
            bio: 'Building Vysera Clean Architecture Web & Flutter Production Core.',
            joinedDate: '2026-08-01',
            appVersion: 'v1.0.0-STABLE',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        )) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    final profileUseCase = ref.read(getProfileUseCaseProvider);
    final summaryUseCase = ref.read(getProfileSummaryUseCaseProvider);

    final resProfile = await profileUseCase.execute();
    final resSummary = await summaryUseCase.execute();

    if (resProfile.isSuccess && resProfile.valueOrNull != null) {
      state = state.copyWith(
        profile: resProfile.valueOrNull!,
        summary: resSummary.valueOrNull ?? {},
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: resProfile.errorOrNull.toString());
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? email,
    String? avatarUrl,
    String? role,
    String? bio,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final updated = state.profile.copyWith(
      name: name ?? state.profile.name,
      email: email ?? state.profile.email,
      avatarUrl: avatarUrl ?? state.profile.avatarUrl,
      role: role ?? state.profile.role,
      bio: bio ?? state.profile.bio,
    );

    final useCase = ref.read(updateProfileUseCaseProvider);
    final res = await useCase.execute(updated);

    if (res.isSuccess && res.valueOrNull != null) {
      state = state.copyWith(profile: res.valueOrNull!, isLoading: false);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
      return false;
    }
  }

  Future<void> refresh() async {
    await loadProfile();
  }
}

final profileNotifierProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref);
});
