import '../entities/activity_entity.dart';

abstract class ActivityRepository {
  Future<List<ActivityEntity>> getTimeline({String? spaceId});
  Future<ActivityEntity> logActivity(ActivityEntity activity);
  Future<void> clearActivityHistory();
}
