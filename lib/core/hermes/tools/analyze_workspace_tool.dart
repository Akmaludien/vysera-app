import '../../domain/repositories/profile_repository.dart';
import 'hermes_tool_interface.dart';

class AnalyzeWorkspaceTool implements HermesTool {
  final ProfileRepository profileRepo;

  AnalyzeWorkspaceTool(this.profileRepo);

  @override
  String get name => 'AnalyzeWorkspaceTool';

  @override
  String get description => 'Calculates health metrics, activity scores, and total item statistics for the workspace.';

  @override
  Map<String, dynamic> get parameters => {};

  @override
  Future<dynamic> execute(Map<String, dynamic> args) async {
    final summary = await profileRepo.getProfileSummary();
    return {
      'status': 'success',
      'workspaceStats': summary,
      'evaluatedAt': DateTime.now().toIso8601String(),
    };
  }
}
