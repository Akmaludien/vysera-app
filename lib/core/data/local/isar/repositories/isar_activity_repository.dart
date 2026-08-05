import 'package:isar/isar.dart';
import '../../../../domain/entities/activity_entity.dart';
import '../../../../domain/repositories/activity_repository.dart';
import '../models/activity_model.dart';

class IsarActivityRepository implements ActivityRepository {
  final Isar isar;

  IsarActivityRepository(this.isar);

  @override
  Future<List<ActivityEntity>> getTimeline({String? spaceId}) async {
    final models = await isar.activityModels.where().findAll();
    if (models.isEmpty) {
      final defaultAct = ActivityEntity(
        id: 'act_1',
        title: 'Completed Bento Grid Task',
        description: 'Marked "Finalize Flutter Today Dashboard Bento Grid" subtask as completed.',
        type: ActivityType.complete,
        targetType: ActivityTargetType.task,
        spaceId: 'spc_q4_strategy',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        updatedAt: DateTime.now(),
      );
      await logActivity(defaultAct);
      return [defaultAct];
    }
    final activities = models.map((m) => m.toEntity()).toList();
    if (spaceId == null) return activities;
    return activities.where((a) => a.spaceId == spaceId).toList();
  }

  @override
  Future<ActivityEntity> logActivity(ActivityEntity activity) async {
    final model = ActivityModel.fromEntity(activity);
    await isar.writeTxn(() async {
      await isar.activityModels.put(model);
    });
    return activity;
  }

  @override
  Future<void> clearActivityHistory() async {
    await isar.writeTxn(() async {
      await isar.activityModels.clear();
    });
  }
}
