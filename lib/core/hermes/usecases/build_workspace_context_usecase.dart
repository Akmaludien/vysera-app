import '../../domain/entities/space_entity.dart';
import '../context/workspace_context_builder.dart';
import '../models/hermes_context.dart';

class BuildWorkspaceContextUseCase {
  final WorkspaceContextBuilder builder;

  BuildWorkspaceContextUseCase(this.builder);

  Future<HermesContext> execute({SpaceEntity? activeSpace, String? conversationId}) {
    return builder.buildContext(activeSpace: activeSpace, conversationId: conversationId);
  }
}
