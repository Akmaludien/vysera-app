import 'package:isar/isar.dart';
import '../../../../domain/entities/profile_entity.dart';
import '../../../../domain/repositories/profile_repository.dart';
import '../models/profile_model.dart';
import '../models/space_model.dart';
import '../models/task_model.dart';
import '../models/note_model.dart';
import '../models/file_model.dart';
import '../models/conversation_model.dart';
import '../models/activity_model.dart';
import '../fast_hash.dart';

class IsarProfileRepository implements ProfileRepository {
  final Isar isar;

  IsarProfileRepository(this.isar);

  @override
  Future<ProfileEntity> getProfile() async {
    final model = await isar.profileModels.get(fastHash('user_akmal_profile'));
    if (model != null) return model.toEntity();

    final defaultProfile = ProfileEntity(
      id: 'user_akmal_profile',
      name: 'Akmal',
      email: 'akmal@vysera.app',
      avatarUrl: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Akmal',
      role: 'Workspace Architect & Lead Engineer',
      bio: 'Building Vysera Clean Architecture Web & Flutter Production Core.',
      joinedDate: '2026-08-01',
      appVersion: 'v1.0.0-STABLE',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now(),
    );
    await updateProfile(defaultProfile);
    return defaultProfile;
  }

  @override
  Future<ProfileEntity> updateProfile(ProfileEntity profile) async {
    final model = ProfileModel.fromEntity(profile);
    await isar.writeTxn(() async {
      await isar.profileModels.put(model);
    });
    return profile;
  }

  @override
  Future<Map<String, dynamic>> getProfileSummary() async {
    final spacesCount = await isar.spaceModels.count();
    final tasksCount = await isar.taskModels.count();
    final notesCount = await isar.noteModels.count();
    final filesCount = await isar.fileModels.count();
    final conversationsCount = await isar.conversationModels.count();
    final activitiesCount = await isar.activityModels.count();

    return {
      'activeSpaceName': 'Q4 Product Strategy',
      'totalSpaces': spacesCount,
      'totalNotes': notesCount,
      'totalTasks': tasksCount,
      'completedTasks': 1,
      'activeTasks': tasksCount > 0 ? tasksCount - 1 : 0,
      'totalFiles': filesCount,
      'totalStorageBytes': 5592000,
      'productivityScore': 88,
      'aiConversationsCount': conversationsCount,
      'recentActivitiesCount': activitiesCount,
    };
  }
}
