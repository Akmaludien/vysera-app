/// Settings Core (WP22-B)
///
/// Fondasi konfigurasi aplikasi menggunakan Clean Architecture:
/// - `domain/`   : entities, repository & service contracts, validation
/// - `data/`     : persistence, mapper, repository & service implementations
/// - `application/` : use cases
/// - `presentation/`: Riverpod providers (siap dikonsumsi UI WP22-A)
library;

export 'application/usecases/export_settings_usecase.dart';
export 'application/usecases/get_settings_usecase.dart';
export 'application/usecases/import_settings_usecase.dart';
export 'application/usecases/remove_ai_provider_usecase.dart';
export 'application/usecases/reset_settings_usecase.dart';
export 'application/usecases/save_ai_provider_usecase.dart';
export 'application/usecases/set_default_ai_provider_usecase.dart';
export 'application/usecases/update_base_settings_usecase.dart';
export 'application/usecases/update_settings_usecase.dart';
export 'application/usecases/watch_settings_usecase.dart';

export 'data/defaults/settings_defaults.dart';
export 'data/mappers/app_settings_mapper.dart';
export 'data/repositories/settings_storage_repository.dart';
export 'data/services/settings_service_impl.dart';
export 'data/storage/in_memory_settings_storage.dart';
export 'data/storage/settings_storage.dart';
export 'data/storage/storage_service_settings_storage.dart';

export 'domain/entities/ai_provider_config.dart';
export 'domain/entities/app_settings.dart';
export 'domain/repositories/settings_repository.dart';
export 'domain/services/settings_service.dart';
export 'domain/validation/settings_validation_result.dart';
export 'domain/validation/settings_validator.dart';

export 'presentation/providers/settings_core_providers.dart';
