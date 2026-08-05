import '../models/memory_entry.dart';
import '../services/workspace_snapshot_service.dart';

class CreateWorkspaceSnapshotUseCase {
  final WorkspaceSnapshotService service;

  CreateWorkspaceSnapshotUseCase(this.service);

  Future<MemoryEntry> execute({String? spaceId}) {
    return service.createSnapshot(spaceId: spaceId);
  }
}
