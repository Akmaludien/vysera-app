import '../../../shared/result.dart';
import '../entities/profile_entity.dart';
import '../repositories/profile_repository.dart';

class GetProfileUseCase {
  final ProfileRepository repository;
  GetProfileUseCase(this.repository);

  Future<Result<ProfileEntity, Exception>> execute() async {
    try {
      final profile = await repository.getProfile();
      return Result.success(profile);
    } catch (e) {
      return Result.failure(Exception('Failed to get profile: $e'));
    }
  }
}

class UpdateProfileUseCase {
  final ProfileRepository repository;
  UpdateProfileUseCase(this.repository);

  Future<Result<ProfileEntity, Exception>> execute(ProfileEntity profile) async {
    try {
      final updated = await repository.updateProfile(profile);
      return Result.success(updated);
    } catch (e) {
      return Result.failure(Exception('Failed to update profile: $e'));
    }
  }
}

class GetProfileSummaryUseCase {
  final ProfileRepository repository;
  GetProfileSummaryUseCase(this.repository);

  Future<Result<Map<String, dynamic>, Exception>> execute() async {
    try {
      final summary = await repository.getProfileSummary();
      return Result.success(summary);
    } catch (e) {
      return Result.failure(Exception('Failed to get profile summary: $e'));
    }
  }
}
