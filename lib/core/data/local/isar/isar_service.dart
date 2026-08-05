import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'models/space_model.dart';
import 'models/task_model.dart';
import 'models/note_model.dart';
import 'models/file_model.dart';
import 'models/calendar_model.dart';
import 'models/conversation_model.dart';
import 'models/notification_model.dart';
import 'models/activity_model.dart';
import 'models/profile_model.dart';
import 'models/settings_model.dart';

class IsarService {
  static IsarService? _instance;
  late final Isar isar;

  IsarService._internal(this.isar);

  static IsarService get instance {
    if (_instance == null) {
      throw StateError('IsarService has not been initialized. Call IsarService.init() first.');
    }
    return _instance!;
  }

  static Future<IsarService> init({String? directoryPath}) async {
    if (_instance != null) return _instance!;

    final dirPath = directoryPath ?? (await getApplicationDocumentsDirectory()).path;

    final isarInstance = await Isar.open(
      [
        SpaceModelSchema,
        TaskModelSchema,
        NoteModelSchema,
        FileModelSchema,
        CalendarModelSchema,
        ConversationModelSchema,
        NotificationModelSchema,
        ActivityModelSchema,
        ProfileModelSchema,
        SettingsModelSchema,
      ],
      directory: dirPath,
      name: 'vysera_isar_db',
    );

    _instance = IsarService._internal(isarInstance);
    return _instance!;
  }
}
