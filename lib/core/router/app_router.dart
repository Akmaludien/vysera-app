import 'package:go_router/go_router.dart';
import '../../presentation/layouts/app_shell.dart';
import '../../shared/shared.dart';
import '../../features/today/screens/today_dashboard_screen.dart';
import '../../features/spaces/screens/spaces_list_screen.dart';
import '../../features/spaces/screens/space_detail_screen.dart';
import '../../features/notes/screens/notes_list_screen.dart';
import '../../features/notes/screens/note_detail_screen.dart';
import '../../features/tasks/screens/tasks_list_screen.dart';
import '../../features/tasks/screens/task_detail_screen.dart';
import '../../features/files/screens/files_screen.dart';
import '../../features/files/screens/file_detail_screen.dart';
import '../../features/calendar/screens/calendar_screen.dart';
import '../../features/ai/screens/ai_assistant_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/notifications/screens/notification_center_screen.dart';
import '../../features/activity/screens/activity_timeline_screen.dart';
import '../../features/productivity/screens/productivity_dashboard_screen.dart';

/// Declarative GoRouter configuration with ShellRoute & Nested Navigation
class AppRouter {
  static const String today = '/today';
  static const String spaces = '/spaces';
  static const String spaceDetail = '/space-detail';
  static const String notes = '/notes';
  static const String noteDetail = '/note-detail';
  static const String tasks = '/tasks';
  static const String taskDetail = '/task-detail';
  static const String calendar = '/calendar';
  static const String files = '/files';
  static const String fileDetail = '/file-detail';
  static const String ai = '/ai';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  static const String activity = '/activity';
  static const String productivity = '/productivity';

  static final GoRouter router = GoRouter(
    initialLocation: today,
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => today,
      ),
      ShellRoute(
        builder: (context, state, child) {
          return VyseraAppShell(
            currentLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: today,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const TodayDashboardScreen(),
            ),
          ),
          GoRoute(
            path: spaces,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const SpacesListScreen(),
            ),
          ),
          GoRoute(
            path: spaceDetail,
            pageBuilder: (context, state) {
              final spaceId = state.uri.queryParameters['id'];
              return PageTransition.fade(
                key: state.pageKey,
                child: SpaceDetailScreen(spaceId: spaceId),
              );
            },
          ),
          GoRoute(
            path: notes,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const NotesListScreen(),
            ),
          ),
          GoRoute(
            path: noteDetail,
            pageBuilder: (context, state) {
              final noteId = state.uri.queryParameters['id'];
              return PageTransition.fade(
                key: state.pageKey,
                child: NoteDetailScreen(noteId: noteId),
              );
            },
          ),
          GoRoute(
            path: tasks,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const TasksListScreen(),
            ),
          ),
          GoRoute(
            path: taskDetail,
            pageBuilder: (context, state) {
              final taskId = state.uri.queryParameters['id'];
              return PageTransition.fade(
                key: state.pageKey,
                child: TaskDetailScreen(taskId: taskId),
              );
            },
          ),
          GoRoute(
            path: calendar,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const CalendarScreen(),
            ),
          ),
          GoRoute(
            path: files,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const FilesScreen(),
            ),
          ),
          GoRoute(
            path: fileDetail,
            pageBuilder: (context, state) {
              final fileId = state.uri.queryParameters['id'];
              return PageTransition.fade(
                key: state.pageKey,
                child: FileDetailScreen(fileId: fileId),
              );
            },
          ),
          GoRoute(
            path: ai,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const AIAssistantScreen(),
            ),
          ),
          GoRoute(
            path: '/ai-assistant',
            redirect: (context, state) => ai,
          ),
          GoRoute(
            path: settings,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const SettingsScreen(),
            ),
          ),
          GoRoute(
            path: profile,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const ProfileScreen(),
            ),
          ),
          GoRoute(
            path: notifications,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const NotificationCenterScreen(),
            ),
          ),
          GoRoute(
            path: activity,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const ActivityTimelineScreen(),
            ),
          ),
          GoRoute(
            path: productivity,
            pageBuilder: (context, state) => PageTransition.fade(
              key: state.pageKey,
              child: const ProductivityDashboardScreen(),
            ),
          ),
        ],
      ),
    ],
  );
}
