import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/domain/entities/file_entity.dart';
import '../../../core/domain/usecases/file_usecases.dart';
import '../../../core/domain/entities/activity_entity.dart';
import '../../../core/domain/entities/notification_entity.dart';
import '../../../core/state/providers/app_providers.dart';
import '../../today/providers/today_dashboard_providers.dart';
import '../../activity/providers/activity_providers.dart';
import '../../notifications/providers/notification_providers.dart';
import '../engine/file_preview_engine.dart';

final getFilesUseCaseProvider = Provider((ref) => GetFilesUseCase(ref.watch(fileRepoProvider)));
final saveFileUseCaseProvider = Provider((ref) => SaveFileUseCase(ref.watch(fileRepoProvider)));
final deleteFileUseCaseProvider = Provider((ref) => DeleteFileUseCase(ref.watch(fileRepoProvider)));

/// File category filter (matches Web MVP chips).
class FileCategory {
  static const String all = 'all';
  static const String images = 'images';
  static const String documents = 'documents';
  static const String archives = 'archives';
  static const String others = 'others';
}

/// Sort options for the Files Module.
class FileSortBy {
  static const String newest = 'newest';
  static const String oldest = 'oldest';
  static const String nameAsc = 'name_asc';
  static const String nameDesc = 'name_desc';
  static const String largest = 'largest';
  static const String smallest = 'smallest';
}

class FilesState {
  final List<FileEntity> files;
  final String viewMode; // 'grid' | 'list'
  final String searchQuery;
  final String selectedCategory; // FileCategory
  final String? selectedTag; // tag filter (null = all)
  final String? selectedFileType; // FilePreviewType name filter (null = all)
  final String sortBy; // FileSortBy
  final String? selectedFileId;
  final bool isLoading;
  final String? error;

  const FilesState({
    this.files = const [],
    this.viewMode = 'grid',
    this.searchQuery = '',
    this.selectedCategory = FileCategory.all,
    this.selectedTag,
    this.selectedFileType,
    this.sortBy = FileSortBy.newest,
    this.selectedFileId,
    this.isLoading = false,
    this.error,
  });

  /// All unique tags across the current file set (for tag filter chips).
  List<String> get allTags {
    final set = <String>{};
    for (final f in files) {
      set.addAll(f.tags);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<FileEntity> get filteredFiles {
    var filtered = files.where((f) {
      final q = searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          f.name.toLowerCase().contains(q) ||
          f.tags.any((t) => t.toLowerCase().contains(q));

      final matchesCategory = _matchesCategory(f, selectedCategory);
      final matchesTag = selectedTag == null || f.tags.contains(selectedTag);
      final matchesType = selectedFileType == null || FilePreviewEngine.getPreviewType(f).name == selectedFileType;

      return matchesSearch && matchesCategory && matchesTag && matchesType;
    }).toList();

    // Sorting
    switch (sortBy) {
      case FileSortBy.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case FileSortBy.oldest:
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case FileSortBy.nameAsc:
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case FileSortBy.nameDesc:
        filtered.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case FileSortBy.largest:
        filtered.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
        break;
      case FileSortBy.smallest:
        filtered.sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));
        break;
      default:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  FileEntity? fileById(String? id) {
    if (id == null) return null;
    for (final f in files) {
      if (f.id == id) return f;
    }
    return null;
  }

  bool _matchesCategory(FileEntity f, String category) {
    final type = FilePreviewEngine.getPreviewType(f);
    switch (category) {
      case FileCategory.images:
        return type == FilePreviewType.image;
      case FileCategory.documents:
        return type == FilePreviewType.pdf ||
            type == FilePreviewType.document ||
            type == FilePreviewType.text;
      case FileCategory.archives:
        return type == FilePreviewType.archive;
      case FileCategory.others:
        return type == FilePreviewType.generic;
      default:
        return true;
    }
  }

  FilesState copyWith({
    List<FileEntity>? files,
    String? viewMode,
    String? searchQuery,
    String? selectedCategory,
    String? selectedTag,
    bool clearSelectedTag = false,
    String? selectedFileType,
    bool clearSelectedFileType = false,
    String? sortBy,
    String? selectedFileId,
    bool clearSelectedFileId = false,
    bool? isLoading,
    String? error,
  }) {
    return FilesState(
      files: files ?? this.files,
      viewMode: viewMode ?? this.viewMode,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedTag: clearSelectedTag ? null : (selectedTag ?? this.selectedTag),
      selectedFileType: clearSelectedFileType ? null : (selectedFileType ?? this.selectedFileType),
      sortBy: sortBy ?? this.sortBy,
      selectedFileId: clearSelectedFileId ? null : (selectedFileId ?? this.selectedFileId),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class FilesNotifier extends StateNotifier<FilesState> {
  final Ref ref;

  FilesNotifier(this.ref) : super(const FilesState()) {
    loadFiles();
  }

  Future<void> loadFiles() async {
    state = state.copyWith(isLoading: true, error: null);
    final activeSpace = ref.read(activeSpaceProvider);
    final useCase = ref.read(getFilesUseCaseProvider);

    final res = await useCase.execute(spaceId: activeSpace?.id);

    if (res.isSuccess) {
      state = state.copyWith(
        files: res.valueOrNull ?? [],
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: false, error: res.errorOrNull.toString());
    }
  }

  void setViewMode(String mode) {
    state = state.copyWith(viewMode: mode);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSelectedCategory(String category) => setCategory(category);

  void setSelectedTag(String? tag) {
    state = state.copyWith(selectedTag: tag);
  }

  void setSelectedFileType(String? type) {
    state = state.copyWith(selectedFileType: type);
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
  }

  void selectFile(String? id) {
    state = state.copyWith(selectedFileId: id);
  }

  Future<bool> saveFile({
    FileEntity? file,
    String? name,
    String? extension,
    int? sizeBytes,
    String? mimeType,
    List<String>? tags,
  }) async {
    final activeSpace = ref.read(activeSpaceProvider);
    final entity = file ??
        FileEntity(
          id: 'file_${DateTime.now().millisecondsSinceEpoch}',
          name: name ?? 'Untitled_File',
          sizeBytes: sizeBytes ?? 1024,
          mimeType: mimeType ?? 'application/octet-stream',
          extension: extension ?? 'bin',
          storagePath: '/uploads/${name ?? 'file'}',
          spaceId: activeSpace?.id,
          tags: tags ?? const [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

    final useCase = ref.read(saveFileUseCaseProvider);
    final res = await useCase.execute(entity);
    if (res.isSuccess) {
      await loadFiles();
      return true;
    }
    return false;
  }

  /// Updates an existing file's metadata (persisted via SaveFileUseCase).
  Future<bool> updateFile(FileEntity file) async {
    final updated = FileEntity(
      id: file.id,
      name: file.name,
      sizeBytes: file.sizeBytes,
      mimeType: file.mimeType,
      extension: file.extension,
      storagePath: file.storagePath,
      spaceId: file.spaceId,
      tags: file.tags,
      createdAt: file.createdAt,
      updatedAt: DateTime.now(),
    );
    final useCase = ref.read(saveFileUseCaseProvider);
    final res = await useCase.execute(updated);
    if (res.isSuccess) {
      await loadFiles();
      return true;
    }
    return false;
  }

  Future<bool> deleteFile(String id) async {
    final useCase = ref.read(deleteFileUseCaseProvider);
    final res = await useCase.execute(id);
    if (res.isSuccess) {
      if (state.selectedFileId == id) {
        state = state.copyWith(clearSelectedFileId: true);
      }
      await loadFiles();
      return true;
    }
    return false;
  }

  /// Logs an activity entry (Activity Timeline integration).
  Future<void> logFileActivity({
    required String title,
    required String description,
    required ActivityType type,
    String? spaceId,
  }) async {
    final useCase = ref.read(logActivityUseCaseProvider);
    final now = DateTime.now();
    await useCase.execute(ActivityEntity(
      id: 'act_file_${now.millisecondsSinceEpoch}',
      title: title,
      description: description,
      type: type,
      targetType: ActivityTargetType.file,
      spaceId: spaceId,
      timestamp: now,
      createdAt: now,
      updatedAt: now,
    ));
    ref.read(activityNotifierProvider.notifier).loadTimeline();
  }

  /// Schedules a notification (Notification Engine integration).
  Future<void> notifyFileEvent({
    required String title,
    required String message,
    NotificationType type = NotificationType.system,
    NotificationPriority priority = NotificationPriority.medium,
    String? spaceId,
  }) async {
    final useCase = ref.read(scheduleNotificationUseCaseProvider);
    final now = DateTime.now();
    await useCase.execute(NotificationEntity(
      id: 'notif_file_${now.millisecondsSinceEpoch}',
      title: title,
      message: message,
      type: type,
      priority: priority,
      status: NotificationStatus.delivered,
      isRead: false,
      spaceId: spaceId,
      createdAt: now,
      updatedAt: now,
    ));
    ref.read(notificationNotifierProvider.notifier).loadNotifications();
  }

  Future<void> refresh() async {
    await loadFiles();
  }
}

final filesNotifierProvider = StateNotifierProvider<FilesNotifier, FilesState>((ref) {
  return FilesNotifier(ref);
});
