import '../../../shared/result.dart';
import '../entities/activity_entity.dart';
import '../repositories/activity_repository.dart';

class GetTimelineUseCase {
  final ActivityRepository repository;
  GetTimelineUseCase(this.repository);

  Future<Result<List<ActivityEntity>, Exception>> execute({String? spaceId}) async {
    try {
      final list = await repository.getTimeline(spaceId: spaceId);
      return Result.success(list);
    } catch (e) {
      return Result.failure(Exception('Failed to get activity timeline: $e'));
    }
  }
}

class LogActivityUseCase {
  final ActivityRepository repository;
  LogActivityUseCase(this.repository);

  Future<Result<ActivityEntity, Exception>> execute(ActivityEntity activity) async {
    try {
      final logged = await repository.logActivity(activity);
      return Result.success(logged);
    } catch (e) {
      return Result.failure(Exception('Failed to log activity: $e'));
    }
  }
}

class ClearActivityUseCase {
  final ActivityRepository repository;
  ClearActivityUseCase(this.repository);

  Future<Result<void, Exception>> execute() async {
    try {
      await repository.clearActivityHistory();
      return Result.success(null);
    } catch (e) {
      return Result.failure(Exception('Failed to clear activity history: $e'));
    }
  }
}
