import '../../../shared/result.dart';
import '../entities/settings_entity.dart';
import '../repositories/settings_repository.dart';

class GetSettingsUseCase {
  final SettingsRepository repository;
  GetSettingsUseCase(this.repository);

  Future<Result<SettingsEntity, Exception>> execute() async {
    try {
      final settings = await repository.getSettings();
      return Result.success(settings);
    } catch (e) {
      return Result.failure(Exception('Failed to get settings: $e'));
    }
  }
}

class UpdateSettingsUseCase {
  final SettingsRepository repository;
  UpdateSettingsUseCase(this.repository);

  Future<Result<SettingsEntity, Exception>> execute(SettingsEntity settings) async {
    try {
      final updated = await repository.updateSettings(settings);
      return Result.success(updated);
    } catch (e) {
      return Result.failure(Exception('Failed to update settings: $e'));
    }
  }
}

class ResetSettingsUseCase {
  final SettingsRepository repository;
  ResetSettingsUseCase(this.repository);

  Future<Result<SettingsEntity, Exception>> execute() async {
    try {
      final reset = await repository.resetSettings();
      return Result.success(reset);
    } catch (e) {
      return Result.failure(Exception('Failed to reset settings: $e'));
    }
  }
}

class ExportWorkspaceUseCase {
  final SettingsRepository repository;
  ExportWorkspaceUseCase(this.repository);

  Future<Result<String, Exception>> execute() async {
    try {
      final jsonPayload = await repository.exportWorkspace();
      return Result.success(jsonPayload);
    } catch (e) {
      return Result.failure(Exception('Failed to export workspace: $e'));
    }
  }
}

class ImportWorkspaceUseCase {
  final SettingsRepository repository;
  ImportWorkspaceUseCase(this.repository);

  Future<Result<bool, Exception>> execute(String jsonPayload) async {
    try {
      final ok = await repository.importWorkspace(jsonPayload);
      return Result.success(ok);
    } catch (e) {
      return Result.failure(Exception('Failed to import workspace: $e'));
    }
  }
}
